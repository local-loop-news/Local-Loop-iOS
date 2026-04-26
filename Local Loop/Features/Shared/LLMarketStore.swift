import Foundation
import Observation

@MainActor
@Observable
final class LLMarketStore {
    private let defaults: UserDefaults
    private let locationService: any LLLocationService
    private let resolver: any LLMarketResolver

    var currentMarket: LLMarket
    var selectionMode: LLMarketSelectionMode
    var lastResolvedAt: Date?

    init(
        defaults: UserDefaults = .standard,
        locationService: (any LLLocationService)? = nil,
        resolver: (any LLMarketResolver)? = nil
    ) {
        self.defaults = defaults
        self.locationService = locationService ?? LLCoreLocationService()
        self.resolver = resolver ?? LLDefaultMarketResolver()

        if let rawSelectionMode = defaults.string(forKey: SettingsKeys.marketSelectionMode),
            let parsedMode = LLMarketSelectionMode(rawValue: rawSelectionMode)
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

    func setManualMarket(_ market: LLMarket) {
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

enum LLMarketSelectionMode: String {
    case automaticLocation = "automatic_location"
    case manual
}
