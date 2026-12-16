import SwiftUI

// Hooks for simulator hot reload (scripts/hotreload, docs/hot-reload.md).
//
// The hot reload engine (InjectionLite) is injected into the app at launch
// and is never linked into it. It swaps in recompiled functions and posts
// notifications by name, which this file listens for. In Release builds every
// hook here compiles to nothing.

#if DEBUG
@Observable
final class HotReload {
    static let shared = HotReload()

    struct Status: Identifiable, Equatable {
        let id = UUID()
        let ok: Bool
        let file: String
        let ms: Int?
        let error: String?
    }

    /// Bumped after each reload. Views read it in `hotReloadable()` so
    /// SwiftUI runs their `body` again with the new code.
    private(set) var generation = 0
    /// Latest result, shown briefly by the status pill.
    private(set) var status: Status?

    private init() {
        let center = NotificationCenter.default
        // Posted by InjectionLite once new code is bound in.
        center.addObserver(forName: Notification.Name("INJECTION_BUNDLE_NOTIFICATION"), object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { HotReload.shared.generation += 1 }
        }
        // Posted by the hot reload shim (tools/HotReload) with timing or errors.
        center.addObserver(forName: Notification.Name("HotReloadStatus"), object: nil, queue: .main) { note in
            let info = note.userInfo ?? [:]
            let status = Status(
                ok: info["ok"] as? Bool ?? false,
                file: info["file"] as? String ?? "",
                ms: info["ms"] as? Int,
                error: info["error"] as? String
            )
            MainActor.assumeIsolated { HotReload.shared.status = status }
        }
    }
}

extension View {
    /// Re-runs this view's `body` after a hot reload. Add it to the end of
    /// every `body`. Erasing to `AnyView` keeps the view's type stable when a
    /// reload changes the structure of `body`.
    func hotReloadable() -> some View {
        _ = HotReload.shared.generation // tracked by SwiftUI for the enclosing body
        return AnyView(self)
    }

    /// Shows "Reloaded File.swift · 420 ms" or "File.swift didn't compile"
    /// at the top of the screen. Apply once, at the root view.
    func hotReloadStatusPill() -> some View {
        overlay(alignment: .top) { HotReloadStatusPill() }
    }
}

private struct HotReloadStatusPill: View {
    @State private var visible: HotReload.Status?

    var body: some View {
        Group {
            if let status = visible {
                HStack(spacing: 6) {
                    Image(systemName: status.ok ? "bolt.fill" : "exclamationmark.triangle.fill")
                    Text(label(for: status))
                        .lineLimit(2)
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(status.ok ? Color.green.opacity(0.9) : Color.red.opacity(0.9), in: Capsule())
                .shadow(radius: 4, y: 2)
                .padding(.top, 4)
                .padding(.horizontal, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
                .accessibilityIdentifier("hotReloadStatusPill")
            }
        }
        .allowsHitTesting(false)
        .animation(.snappy, value: visible)
        .onChange(of: HotReload.shared.status) { _, status in
            visible = status
            guard let status else { return }
            Task {
                try? await Task.sleep(for: .seconds(status.ok ? 2 : 5))
                if visible?.id == status.id { visible = nil }
            }
        }
        .hotReloadable()
    }

    private func label(for status: HotReload.Status) -> String {
        if status.ok {
            return "Reloaded \(status.file)" + (status.ms.map { " · \($0) ms" } ?? "")
        }
        let detail = status.error.flatMap { $0.components(separatedBy: "error: ").last }
        return "\(status.file) didn't compile" + (detail.map { ": \($0)" } ?? "")
    }
}
#else
extension View {
    func hotReloadable() -> Self { self }
    func hotReloadStatusPill() -> Self { self }
}
#endif
