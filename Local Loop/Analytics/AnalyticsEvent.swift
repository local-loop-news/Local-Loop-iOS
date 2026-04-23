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
        }
    }
}
