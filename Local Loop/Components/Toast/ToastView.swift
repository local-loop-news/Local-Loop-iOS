import SwiftUI

/// The card rendered for a single ``ToastMessage``.
struct ToastView: View {
    let message: ToastMessage
    let onDismiss: () -> Void

    private var iconName: String {
        switch message.style {
        case .success:
            return "checkmark.circle.fill"
        case .info:
            return "info.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .error:
            return "xmark.octagon.fill"
        }
    }

    private var tint: Color {
        switch message.style {
        case .success:
            return LLColor.accentSuccess
        case .info:
            return LLColor.accentPrimary
        case .warning:
            return LLColor.accentWarning
        case .error:
            return LLColor.accentError
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconName)
                .font(.system(size: 18))
                .foregroundStyle(tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(message.title)
                    .localLoopTextStyle(.subheadline, color: LLColor.textPrimary)

                if let message = message.message {
                    Text(message)
                        .localLoopTextStyle(.footnote, color: LLColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: 360, alignment: .leading)
        .background(LLColor.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(LLColor.borderSubtle, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        .contentShape(.rect)
        .onTapGesture(perform: onDismiss)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(message.accessibilityAnnouncement)
        .accessibilityHint("Double tap to dismiss")
        .hotReloadable()
    }
}

/// Hosts the app's toast above `content`, anchored below the top safe area.
///
/// - Note: SwiftUI presents sheets in their own window, so a toast will not appear
///   above a modal sheet. Dismiss the sheet first, then show the toast.
extension View {
    @ViewBuilder
    func toastOverlay(_ center: ToastCenter) -> some View {
        overlay(alignment: .top) {
            if let message = center.current {
                ToastView(message: message, onDismiss: { center.dismiss() })
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

#Preview("Success") {
    VStack(spacing: 0) {
        ToastView(
            message: ToastMessage(
                title: "Thank you so much",
                message: "Your donation directly supports Local Loop and keeping us ad-free.",
                style: .success
            ),
            onDismiss: {}
        )
        .padding(.horizontal, 16)
        .padding(.top, 16)

        Spacer()
    }
    .background(LLColor.surfaceBase)
}

#Preview("Title only") {
    VStack(spacing: 0) {
        ToastView(message: ToastMessage(title: "Article saved", style: .info), onDismiss: {})
            .padding(.horizontal, 16)
            .padding(.top, 16)

        Spacer()
    }
    .background(LLColor.surfaceBase)
}

#Preview("Error") {
    VStack(spacing: 0) {
        ToastView(
            message: ToastMessage(
                title: "Couldn't refresh",
                message: "Check your connection and try again.",
                style: .error
            ),
            onDismiss: {}
        )
        .padding(.horizontal, 16)
        .padding(.top, 16)

        Spacer()
    }
    .background(LLColor.surfaceBase)
}