import Foundation
import Observation

@MainActor
@Observable
final class LLFeedStore {
    @ObservationIgnored private let apiClient: LLAPIClient

    var isLoading = false
    var articles: [LLArticleDTO] = []
    var sourceFailures: [String] = []
    var lastUpdated: Date?
    var errorMessage: String?

    init(apiClient: LLAPIClient = LLAPIClient()) {
        self.apiClient = apiClient
    }

    func loadFeed(force: Bool = false) async {
        if isLoading {
            return
        }

        if !force && !articles.isEmpty {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await apiClient.fetchFeed()
            articles = response.articles
            sourceFailures = response.sourceFailures
            lastUpdated = response.generatedAt
            errorMessage = nil
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
