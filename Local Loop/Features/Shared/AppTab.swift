import Foundation

enum AppTab: Hashable {
    case feed
    case sources
    case saved
    case live
    case settings

    var title: String {
        switch self {
        case .feed:
            return "Feed"
        case .sources:
            return "Sources"
        case .saved:
            return "Saved"
        case .live:
            return "Live"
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
        case .live:
            return "antenna.radiowaves.left.and.right"
        case .settings:
            return "gearshape"
        }
    }
}
