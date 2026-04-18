import Foundation

enum AppTab: Hashable {
    case feed
    case sources
    case saved

    var title: String {
        switch self {
        case .feed:
            return "Feed"
        case .sources:
            return "Sources"
        case .saved:
            return "Saved"
        }
    }

    var systemImageName: String {
        switch self {
        case .feed:
            return "wave.3.up"//"newspaper"
        case .sources:
            return "square.3.layers.3d"
        case .saved:
            return "bookmark"
        }
    }
}

// TODO: add a live tab that uses "dot.radiowaves.left.and.right" plus a badge during severe weather coverage
