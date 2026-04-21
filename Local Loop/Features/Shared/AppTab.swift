import Foundation

enum AppTab: Hashable {
    case feed
    case live
    case sources
    case saved

    var title: String {
        switch self {
        case .feed:
            return "Feed"
        case .live:
            return "Live"
        case .sources:
            return "Sources"
        case .saved:
            return "Saved"
        }
    }

    var icon: String {
        switch self {
        case .feed:
            return "newspaper"
        case .live:
            return "antenna.radiowaves.left.and.right"
        case .sources:
            return "building.columns"
        case .saved:
            return "bookmark"
        }
    }
}
