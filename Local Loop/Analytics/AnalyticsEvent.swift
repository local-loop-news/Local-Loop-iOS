import Foundation

enum AnalyticsEvent {
    case tabSelected(tab: String)
    case feedLoaded(
        category: String,
        articleCount: Int,
        sourceFailuresCount: Int,
        durationMilliseconds: Int,
        trigger: String
    )
    case feedLoadFailed(category: String, errorType: String, trigger: String)
    case feedCategorySelected(category: String)
    case articleOpened(sourceID: String, category: String, hasImage: Bool)
    case articleReadFullStoryTapped(sourceID: String, category: String, openMode: String)
    case sourceToggled(sourceID: String, enabled: Bool)
    case settingChanged(name: String, value: String)
    case supportCTAViewed(state: String)
    case supportCTATapped(state: String, action: String)
    case supportPurchaseStarted(productID: String, productType: String)
    case supportPurchaseSucceeded(productID: String, productType: String)
    case supportPurchaseCancelled(productID: String, productType: String)
    case supportPurchaseFailed(productID: String, productType: String, errorType: String)
    case supportRestoreStarted
    case supportRestoreSucceeded(hasActiveSubscription: Bool)
    case supportRestoreFailed(errorType: String)
    case weatherAlertButtonShown(marketID: String, trigger: String)
    case weatherAlertButtonTapped(marketID: String)
    case liveScreenViewed(marketID: String, stationCount: Int)
    case liveStreamTapped(stationID: String, marketID: String, openMode: String)

    var name: String {
        switch self {
        case .tabSelected:
            return "tab_selected"
        case .feedLoaded:
            return "feed_loaded"
        case .feedLoadFailed:
            return "feed_load_failed"
        case .feedCategorySelected:
            return "feed_category_selected"
        case .articleOpened:
            return "article_opened"
        case .articleReadFullStoryTapped:
            return "article_read_full_story_tapped"
        case .sourceToggled:
            return "source_toggled"
        case .settingChanged:
            return "setting_changed"
        case .supportCTAViewed:
            return "support_cta_viewed"
        case .supportCTATapped:
            return "support_cta_tapped"
        case .supportPurchaseStarted:
            return "support_purchase_started"
        case .supportPurchaseSucceeded:
            return "support_purchase_succeeded"
        case .supportPurchaseCancelled:
            return "support_purchase_cancelled"
        case .supportPurchaseFailed:
            return "support_purchase_failed"
        case .supportRestoreStarted:
            return "support_restore_started"
        case .supportRestoreSucceeded:
            return "support_restore_succeeded"
        case .supportRestoreFailed:
            return "support_restore_failed"
        case .weatherAlertButtonShown:
            return "weather_alert_button_shown"
        case .weatherAlertButtonTapped:
            return "weather_alert_button_tapped"
        case .liveScreenViewed:
            return "live_screen_viewed"
        case .liveStreamTapped:
            return "live_stream_tapped"
        }
    }

    var parameters: [String: Any] {
        switch self {
        case let .tabSelected(tab):
            return ["tab": tab]
        case let .feedLoaded(category, articleCount, sourceFailuresCount, durationMilliseconds, trigger):
            return [
                "category": category,
                "article_count": articleCount,
                "source_failures_count": sourceFailuresCount,
                "duration_ms": durationMilliseconds,
                "trigger": trigger,
            ]
        case let .feedLoadFailed(category, errorType, trigger):
            return [
                "category": category,
                "error_type": errorType,
                "trigger": trigger,
            ]
        case let .feedCategorySelected(category):
            return ["category": category]
        case let .articleOpened(sourceID, category, hasImage):
            return [
                "source_id": sourceID,
                "category": category,
                "has_image": hasImage,
            ]
        case let .articleReadFullStoryTapped(sourceID, category, openMode):
            return [
                "source_id": sourceID,
                "category": category,
                "open_mode": openMode,
            ]
        case let .sourceToggled(sourceID, enabled):
            return [
                "source_id": sourceID,
                "enabled": enabled,
            ]
        case let .settingChanged(name, value):
            return [
                "setting_name": name,
                "value": value,
            ]
        case let .supportCTAViewed(state):
            return ["state": state]
        case let .supportCTATapped(state, action):
            return [
                "state": state,
                "action": action,
            ]
        case let .supportPurchaseStarted(productID, productType):
            return [
                "product_id": productID,
                "product_type": productType,
            ]
        case let .supportPurchaseSucceeded(productID, productType):
            return [
                "product_id": productID,
                "product_type": productType,
            ]
        case let .supportPurchaseCancelled(productID, productType):
            return [
                "product_id": productID,
                "product_type": productType,
            ]
        case let .supportPurchaseFailed(productID, productType, errorType):
            return [
                "product_id": productID,
                "product_type": productType,
                "error_type": errorType,
            ]
        case .supportRestoreStarted:
            return [:]
        case let .supportRestoreSucceeded(hasActiveSubscription):
            return ["has_active_subscription": hasActiveSubscription]
        case let .supportRestoreFailed(errorType):
            return ["error_type": errorType]
        case let .weatherAlertButtonShown(marketID, trigger):
            return [
                "market_id": marketID,
                "trigger": trigger,
            ]
        case let .weatherAlertButtonTapped(marketID):
            return [
                "market_id": marketID,
            ]
        case let .liveScreenViewed(marketID, stationCount):
            return [
                "market_id": marketID,
                "station_count": stationCount,
            ]
        case let .liveStreamTapped(stationID, marketID, openMode):
            return [
                "station_id": stationID,
                "market_id": marketID,
                "open_mode": openMode,
            ]
        }
    }
}
