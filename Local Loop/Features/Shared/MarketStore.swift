import Foundation
import Observation

@MainActor
@Observable
final class MarketStore {
    private let defaults: UserDefaults
    private let locationService: any LocationService
    private let resolver: any MarketResolver

    var currentMarket: Market
    var selectionMode: MarketSelectionMode
    var lastResolvedAt: Date?

    init(
        defaults: UserDefaults = .standard,
        locationService: (any LocationService)? = nil,
        resolver: (any MarketResolver)? = nil
    ) {
        self.defaults = defaults
        self.locationService = locationService ?? CoreLocationService()
        self.resolver = resolver ?? LLDefaultMarketResolver()

        if let rawSelectionMode = defaults.string(forKey: SettingsKeys.marketSelectionMode),
            let parsedMode = MarketSelectionMode(rawValue: rawSelectionMode)
        {
            self.selectionMode = parsedMode
        } else {
            self.selectionMode = .automaticLocation
        }

        if let marketID = defaults.string(forKey: SettingsKeys.marketID),
            let market = LLMarketRegistry.market(withID: marketID)
        {
            self.currentMarket = market
        } else {
            self.currentMarket = .omaha
        }
    }

    func refreshFromLocationIfNeeded() async {
        guard selectionMode == .automaticLocation else { return }

        await locationService.requestAuthorizationIfNeeded()
        let location = await locationService.requestCurrentLocation()
        let resolved = resolver.resolveMarket(for: location)

        currentMarket = resolved
        lastResolvedAt = Date()
        persistState()
    }

    func setAutomaticLocationModeAndRefresh() async {
        selectionMode = .automaticLocation
        await refreshFromLocationIfNeeded()
    }

    func setManualMarket(_ market: Market) {
        selectionMode = .manual
        currentMarket = market
        persistState()
    }

    func setAutomaticLocationMode() {
        selectionMode = .automaticLocation
        persistState()
    }

    private func persistState() {
        defaults.set(currentMarket.id, forKey: SettingsKeys.marketID)
        defaults.set(selectionMode.rawValue, forKey: SettingsKeys.marketSelectionMode)
    }
}

enum MarketSelectionMode: String {
    case automaticLocation = "automatic_location"
    case manual
}
