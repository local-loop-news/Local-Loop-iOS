import CoreLocation
import Foundation

struct Market: Equatable {
    let id: String
    let displayName: String
    let center: CLLocationCoordinate2D
}

extension Market {
    static func == (lhs: Market, rhs: Market) -> Bool {
        lhs.id == rhs.id
    }
}

extension Market {
    static let omaha = Market(
        id: "omaha",
        displayName: "Omaha",
        center: CLLocationCoordinate2D(latitude: 41.2565, longitude: -95.9345)
    )
}

enum LLMarketRegistry {
    static let all: [Market] = [.omaha]

    static func market(withID id: String) -> Market? {
        all.first(where: { $0.id == id })
    }
}
