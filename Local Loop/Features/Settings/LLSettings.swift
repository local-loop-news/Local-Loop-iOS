import SwiftUI

enum LLSettingsKeys {
    static let textSize = "settings.textSize"
    static let openLinksBehavior = "settings.openLinksBehavior"
    static let refreshIntervalMinutes = "settings.refreshIntervalMinutes"
    static let showImages = "settings.showImages"
}

enum LLTextSizeOption: String, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small:
            return "Small"
        case .medium:
            return "Medium"
        case .large:
            return "Large"
        }
    }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small:
            return .small
        case .medium:
            return .large
        case .large:
            return .xLarge
        }
    }
}

enum LLLinkOpenBehavior: String, CaseIterable, Identifiable {
    case inAppBrowser
    case externalBrowser

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inAppBrowser:
            return "In App"
        case .externalBrowser:
            return "External Browser"
        }
    }
}

enum LLRefreshIntervalOption: Int, CaseIterable, Identifiable {
    case off = 0
    case every15Minutes = 15
    case every30Minutes = 30
    case every60Minutes = 60

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .off:
            return "Off"
        case .every15Minutes:
            return "Every 15 min"
        case .every30Minutes:
            return "Every 30 min"
        case .every60Minutes:
            return "Every 60 min"
        }
    }
}
