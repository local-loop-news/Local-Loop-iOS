import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class FeedViewModel {
    @ObservationIgnored private let backendService: any LLBackendService
    @ObservationIgnored private let sourcePreferencesStore: SourcePreferencesStore
    @ObservationIgnored private let analytics: any AnalyticsClient

    var selectedCategory: FeedCategory = .all
    var isLoading = false
    var errorMessage: String?
    var sourceFailures: [String] = []
    var articles: [FeedArticle] = []
    var lastUpdated: Date?

    init() {
        self.backendService = LLBackendServiceFactory.makeDefault()
        self.sourcePreferencesStore = SourcePreferencesStore()
        self.analytics = LLAnalyticsFactory.makeDefault()
    }

    init(
        backendService: (any LLBackendService)? = nil,
        sourcePreferencesStore: SourcePreferencesStore,
        analytics: (any AnalyticsClient)? = nil
    ) {
        self.backendService = backendService ?? LLBackendServiceFactory.makeDefault()
        self.sourcePreferencesStore = sourcePreferencesStore
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()
    }

    var featuredArticle: FeedArticle? {
        articles.first
    }

    var remainingArticles: [FeedArticle] {
        Array(articles.dropFirst())
    }

    var hasContent: Bool {
        !articles.isEmpty
    }

    func loadIfNeeded(marketID: String) async {
        if articles.isEmpty {
            await loadFeed(force: true, trigger: .initialLoad, marketID: marketID)
        }
    }

    func refresh(marketID: String) async {
        await loadFeed(force: true, trigger: .manualRefresh, marketID: marketID)
    }

    func refreshForSourcePreferencesChange(marketID: String) async {
        await loadFeed(force: true, trigger: .sourcePreferencesChanged, marketID: marketID)
    }

    func selectCategory(_ category: FeedCategory, marketID: String) async {
        if selectedCategory == category {
            return
        }

        selectedCategory = category
        analytics.track(.feedCategorySelected(category: category.apiValue))
        await loadFeed(force: true, trigger: .categoryChanged, marketID: marketID)
    }

    private func loadFeed(force: Bool, trigger: FeedLoadTrigger, marketID: String) async {
        if isLoading {
            return
        }

        if !force, !articles.isEmpty {
            return
        }

        isLoading = true
        defer { isLoading = false }

        let startedAt = Date()

        do {
            let response = try await backendService.fetchFeed(
                market: marketID,
                category: selectedCategory.apiValue,
                source: nil
            )

            let enabledArticles = response.articles.filter {
                sourcePreferencesStore.isEnabled(sourceID: $0.sourceID)
            }

            articles = enabledArticles.map(FeedArticle.init)
            sourceFailures = response.sourceFailures
            lastUpdated = response.generatedAt
            errorMessage = nil

            let durationMilliseconds = Int(Date().timeIntervalSince(startedAt) * 1_000)
            analytics.track(
                .feedLoaded(
                    category: selectedCategory.apiValue,
                    articleCount: articles.count,
                    sourceFailuresCount: sourceFailures.count,
                    durationMilliseconds: durationMilliseconds,
                    trigger: trigger.rawValue
                )
            )
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            analytics.track(
                .feedLoadFailed(
                    category: selectedCategory.apiValue,
                    errorType: analyticsErrorType(for: error),
                    trigger: trigger.rawValue
                )
            )
        }
    }

    private func analyticsErrorType(for error: Error) -> String {
        if let apiError = error as? LLAPIError {
            switch apiError {
            case .invalidURL:
                return "invalid_url"
            case .transport:
                return "transport"
            case .invalidResponse:
                return "invalid_response"
            case .badStatusCode:
                return "bad_status_code"
            case .decoding:
                return "decoding"
            }
        }

        return "unknown"
    }

    func trackWeatherAlertButtonTap(marketID: String) {
        analytics.track(.weatherAlertButtonTapped(marketID: marketID))
    }
}

private enum FeedLoadTrigger: String {
    case initialLoad = "initial_load"
    case manualRefresh = "manual_refresh"
    case categoryChanged = "category_changed"
    case sourcePreferencesChanged = "source_preferences_changed"
}

enum FeedCategory: String, CaseIterable, Identifiable {
    case all
    case breaking
    case weather
    case sports
    case politics
    case business
    case crime
    case artsEvents

    var id: String {
        rawValue
    }

    var apiValue: String {
        switch self {
        case .artsEvents:
            return "arts-events"
        default:
            return rawValue
        }
    }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .breaking:
            return "Breaking"
        case .weather:
            return "Weather"
        case .sports:
            return "Sports"
        case .politics:
            return "Politics"
        case .business:
            return "Business"
        case .crime:
            return "Crime"
        case .artsEvents:
            return "Arts & Events"
        }
    }
}

struct FeedArticle: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let source: String
    let sourceID: String
    let category: String
    let publishedAt: Date
    let url: URL
    let imageURL: URL?

    init(
        id: String,
        title: String,
        summary: String,
        source: String,
        sourceID: String,
        category: String,
        publishedAt: Date,
        url: URL,
        imageURL: URL?
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.source = source
        self.sourceID = sourceID
        self.category = category
        self.publishedAt = publishedAt
        self.url = url
        self.imageURL = imageURL
    }

    init(dto: LLArticleDTO) {
        id = dto.id
        title = dto.title
        summary = dto.summary
        source = dto.source
        sourceID = dto.sourceID
        category = dto.category
        publishedAt = dto.publishedAt
        url = dto.url
        imageURL = dto.imageURL
    }

    var relativeTimeText: String {
        FeedArticle.relativeDateFormatter.localizedString(for: publishedAt, relativeTo: Date())
    }

    var sourceColor: Color {
        LLSourceColor.color(for: sourceID)
    }

    private static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()
}
