import SwiftUI

enum SettingsKeys {
    static let textSize = "settings.textSize"
    static let appearance = "settings.appearance"
    static let openLinksBehavior = "settings.openLinksBehavior"
    static let refreshIntervalMinutes = "settings.refreshIntervalMinutes"
    static let showImages = "settings.showImages"
    static let hasActiveSupportSubscription = "settings.hasActiveSupportSubscription"
    static let marketID = "settings.market.id"
    static let marketSelectionMode = "settings.market.selectionMode"
    static let hasCompletedOnboarding = "settings.hasCompletedOnboarding"
}

enum TextSizeOption: String, CaseIterable, Identifiable {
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

enum AppearanceOption: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

enum LinkOpenBehavior: String, CaseIterable, Identifiable {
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

    var segmentedTitle: String {
        switch self {
        case .inAppBrowser:
            return "In App"
        case .externalBrowser:
            return "External"
        }
    }
}

enum RefreshIntervalOption: Int, CaseIterable, Identifiable {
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

    var shortTitle: String {
        switch self {
        case .off:
            return "Off"
        case .every15Minutes:
            return "15m"
        case .every30Minutes:
            return "30m"
        case .every60Minutes:
            return "60m"
        }
    }
}

#if DEBUG
enum DebugEnvironmentOption: String, CaseIterable, Identifiable {
    case local
    case mock

    var id: String { rawValue }

    var title: String {
        switch self {
        case .local:
            return "Local"
        case .mock:
            return "Mock"
        }
    }
}

extension SettingsKeys {
    static let debugEnvironment = "settings.debugEnvironment"
    static let debugForceWeatherAlert = "settings.debugForceWeatherAlert"
}
#endif
