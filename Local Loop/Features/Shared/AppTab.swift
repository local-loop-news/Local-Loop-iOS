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

    var systemImageName: String {
        switch self {
        case .feed:
            return "dot.radiowaves.up.forward"
        case .live:
            return "antenna.radiowaves.left.and.right"
        case .sources:
            return "newspaper"
        case .saved:
            return "bookmark"
        }
    }
}
