import Foundation

protocol AnalyticsClient {
    func track(_ event: AnalyticsEvent)
    func setUserProperty(_ value: String?, for key: AnalyticsUserPropertyKey)
}

enum AnalyticsUserPropertyKey: String {
    case appearance
    case textSize = "text_size"
    case openLinksBehavior = "open_links_behavior"
    case refreshIntervalMinutes = "refresh_interval_minutes"
    case showImages = "show_images"
}
