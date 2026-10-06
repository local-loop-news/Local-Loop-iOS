import Foundation

/// A transient, non-modal message shown by ``ToastView``.
///
/// Toasts are ambient feedback: they never require a tap to acknowledge and they
/// must not block the content behind them.
struct ToastMessage: Identifiable, Equatable, Sendable {
    enum Style: Equatable, Sendable {
        case success
        case info
        case warning
        case error
    }

    static let defaultDuration: Duration = .milliseconds(3500)

    let id: UUID
    let title: String
    let message: String?
    let style: Style
    let duration: Duration

    init(
        title: String,
        message: String? = nil,
        style: Style = .info,
        duration: Duration = ToastMessage.defaultDuration
    ) {
        id = UUID()
        self.title = title
        self.message = message
        self.style = style
        self.duration = duration
    }

    /// Text announced to VoiceOver when the toast appears.
    var accessibilityAnnouncement: String {
        if let message {
            return "\(title). \(message)"
        }
        return title
    }
}