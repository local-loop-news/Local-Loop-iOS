import Foundation

protocol LLBackendService {
    func fetchSources(market: String) async throws -> LLSourcesResponse
    func fetchFeed(market: String, category: String?, source: String?) async throws -> LLFeedResponse
    func fetchActiveWeatherAlert(market: String) async throws -> LLWeatherAlertResponse
    func fetchLiveStreams(market: String) async throws -> LLLiveStreamsResponse
}
