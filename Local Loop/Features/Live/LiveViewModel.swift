import Foundation
import Observation

@MainActor
@Observable
final class LiveViewModel {
    @ObservationIgnored private let backendService: any LLBackendService
    @ObservationIgnored private let analytics: any AnalyticsClient

    var stations: [LiveStation] = []
    var isLoading = false
    var errorMessage: String?

    init(
        backendService: (any LLBackendService)? = nil,
        analytics: (any AnalyticsClient)? = nil
    ) {
        self.backendService = backendService ?? LLBackendServiceFactory.makeDefault()
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()
    }

    func loadIfNeeded(marketID: String) async {
        if stations.isEmpty {
            await refresh(marketID: marketID)
        }
    }

    func refresh(marketID: String) async {
        if isLoading {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await backendService.fetchLiveStreams(market: marketID)
            stations = response.stations.map(LiveStation.init)
            errorMessage = nil
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func trackLiveStreamTap(stationID: String, marketID: String, openMode: String) {
        analytics.track(.liveStreamTapped(stationID: stationID, marketID: marketID, openMode: openMode))
    }

    func trackLiveScreenViewed(marketID: String) {
        analytics.track(.liveScreenViewed(marketID: marketID, stationCount: stations.count))
    }
}

struct LiveStation: Identifiable {
    let id: String
    let callSign: String
    let name: String
    let market: String
    let streamURL: URL
    let logoSystemImage: String
    let summary: String
    let isLive: Bool

    init(dto: LLLiveStreamStationDTO) {
        id = dto.id
        callSign = dto.callSign
        name = dto.name
        market = dto.market
        streamURL = dto.streamURL
        logoSystemImage = dto.logoSystemImage ?? "play.tv"
        summary = dto.summary ?? "Live severe weather coverage."
        isLive = dto.isLive
    }
}
