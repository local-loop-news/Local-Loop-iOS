import CoreLocation
import Foundation

protocol LLMarketResolver {
    func resolveMarket(for location: CLLocation?) -> LLMarket
}

struct LLDefaultMarketResolver: LLMarketResolver {
    func resolveMarket(for location: CLLocation?) -> LLMarket {
        guard let location else {
            return .omaha
        }

        let nearest = LLMarketRegistry.all.min(by: {
            location.distance(from: CLLocation(latitude: $0.center.latitude, longitude: $0.center.longitude))
                < location.distance(from: CLLocation(latitude: $1.center.latitude, longitude: $1.center.longitude))
        })

        return nearest ?? .omaha
    }
}
