import Foundation

struct LLAPIClient {
    private let baseURL: URL
    private let httpClient: LLHTTPClient

    init(
        baseURL: URL = LLAPIConfig.baseURL,
        httpClient: LLHTTPClient = LLHTTPClient()
    ) {
        self.baseURL = baseURL
        self.httpClient = httpClient
    }

    func fetchHealth() async throws -> LLHealthResponse {
        let request = try makeGETRequest(path: "/health")
        return try await httpClient.get(request, as: LLHealthResponse.self)
    }

    func fetchSources(market: String = "omaha") async throws -> LLSourcesResponse {
        let request = try makeGETRequest(
            path: "/api/sources",
            queryItems: [URLQueryItem(name: "market", value: market)]
        )
        return try await httpClient.get(request, as: LLSourcesResponse.self)
    }

    func fetchSourceHealth() async throws -> LLSourceHealthResponse {
        let request = try makeGETRequest(path: "/api/source-health")
        return try await httpClient.get(request, as: LLSourceHealthResponse.self)
    }

    func fetchFeed(
        market: String = "omaha",
        category: String? = nil,
        source: String? = nil
    ) async throws -> LLFeedResponse {
        var queryItems = [URLQueryItem(name: "market", value: market)]

        if let category, !category.isEmpty {
            queryItems.append(URLQueryItem(name: "category", value: category))
        }

        if let source, !source.isEmpty {
            queryItems.append(URLQueryItem(name: "source", value: source))
        }

        let request = try makeGETRequest(path: "/api/feed", queryItems: queryItems)
        return try await httpClient.get(request, as: LLFeedResponse.self)
    }

    func fetchActiveWeatherAlert(market: String = "omaha") async throws -> LLWeatherAlertResponse {
        let request = try makeGETRequest(
            path: "/api/weather-alerts/active",
            queryItems: [URLQueryItem(name: "market", value: market)]
        )
        return try await httpClient.get(request, as: LLWeatherAlertResponse.self)
    }

    func fetchLiveStreams(market: String = "omaha") async throws -> LLLiveStreamsResponse {
        let request = try makeGETRequest(
            path: "/api/live-streams",
            queryItems: [URLQueryItem(name: "market", value: market)]
        )
        return try await httpClient.get(request, as: LLLiveStreamsResponse.self)
    }

    private func makeGETRequest(path: String, queryItems: [URLQueryItem] = []) throws -> URLRequest {
        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path

        var components = URLComponents(
            url: baseURL.appendingPathComponent(normalizedPath),
            resolvingAgainstBaseURL: false
        )

        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }

        guard let url = components?.url else {
            throw LLAPIError.invalidURL(path: path)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 15
        return request
    }
}

extension LLAPIClient: LLBackendService {}
