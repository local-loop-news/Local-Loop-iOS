import Foundation
import Observation
import SwiftUI
import UIKit

/// Single source of truth for the app's one-at-a-time toast.
///
/// Host a `ToastView` bound to `current` once (see `View.toastOverlay(_:)`), then
/// any feature can raise feedback with `show(_:)` without owning presentation state.
@MainActor
@Observable
final class ToastCenter {
    private(set) var current: ToastMessage?

    @ObservationIgnored private var dismissTask: Task<Void, Never>?

    /// Shows `message`, replacing any toast already on screen and restarting its timer.
    func show(_ message: ToastMessage) {
        dismissTask?.cancel()
        dismissTask = nil

        withAnimation(.smooth(duration: 0.3)) {
            current = message
        }

        announce(message.accessibilityAnnouncement)

        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: message.duration)
            guard !Task.isCancelled else { return }
            self?.clear()
        }
    }

    /// Hides the current toast immediately.
    func dismiss() {
        dismissTask?.cancel()
        dismissTask = nil

        withAnimation(.smooth(duration: 0.25)) {
            current = nil
        }
    }

    private func clear() {
        dismissTask = nil

        withAnimation(.smooth(duration: 0.25)) {
            current = nil
        }
    }

    private func announce(_ text: String) {
        UIAccessibility.post(notification: .announcement, argument: text)
    }

    deinit {
        dismissTask?.cancel()
    }
}