import CoreLocation
import Foundation

struct LLMarket: Equatable {
    let id: String
    let displayName: String
    let center: CLLocationCoordinate2D
}

extension LLMarket {
    static func == (lhs: LLMarket, rhs: LLMarket) -> Bool {
        lhs.id == rhs.id
    }
}

extension LLMarket {
    static let omaha = LLMarket(
        id: "omaha",
        displayName: "Omaha",
        center: CLLocationCoordinate2D(latitude: 41.2565, longitude: -95.9345)
    )
}

enum LLMarketRegistry {
    static let all: [LLMarket] = [.omaha]

    static func market(withID id: String) -> LLMarket? {
        all.first(where: { $0.id == id })
    }
}
