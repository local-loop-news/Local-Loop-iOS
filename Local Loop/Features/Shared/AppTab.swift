import Foundation

enum AppTab: Hashable {
    case feed
    case sources
    case saved
    case settings

    var title: String {
        switch self {
        case .feed:
            return "Feed"
        case .sources:
            return "Sources"
        case .saved:
            return "Saved"
        case .settings:
            return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .feed:
            return "newspaper"
        case .sources:
            return "building.columns"
        case .saved:
            return "bookmark"
        case .settings:
            return "gearshape"
        }
    }

    var analyticsName: String {
        switch self {
        case .feed:
            return "feed"
        case .sources:
            return "sources"
        case .saved:
            return "saved"
        case .settings:
            return "settings"
        }
    }
}
