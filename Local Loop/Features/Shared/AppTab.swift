import Foundation

enum AppTab: Hashable {
    case feed
    case sources
    case settings
    case saved

    var title: String {
        switch self {
        case .feed:
            return "Feed"
        case .sources:
            return "Sources"
        case .settings:
            return "Settings"
        case .saved:
            return "Saved"
        }
    }

    var systemImageName: String {
        switch self {
        case .feed:
            return "newspaper"
        case .sources:
            return "dot.radiowaves.left.and.right"
        case .settings:
            return "gearshape"
        case .saved:
            return "bookmark"
        }
    }
}
