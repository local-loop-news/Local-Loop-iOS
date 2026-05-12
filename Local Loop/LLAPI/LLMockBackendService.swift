import Foundation

struct LLMockBackendService: LLBackendService {
    func fetchSources(market: String = "omaha") async throws -> LLSourcesResponse {
        LLSourcesResponse(market: market, sources: Self.sources)
    }

    func fetchFeed(
        market: String = "omaha",
        category: String? = nil,
        source: String? = nil
    ) async throws -> LLFeedResponse {
        let normalizedCategory = category?.lowercased()
        let normalizedSource = source?.lowercased()
        let breakingThreshold = Date().addingTimeInterval(-60 * 60)

        let filtered = Self.articles.filter { article in
            let categoryMatches: Bool = {
                guard let normalizedCategory, normalizedCategory != "all" else {
                    return true
                }

                if normalizedCategory == "breaking" {
                    return article.publishedAt >= breakingThreshold
                }

                return article.category == normalizedCategory
            }()

            let sourceMatches = normalizedSource == nil || article.sourceID.lowercased() == normalizedSource
            return categoryMatches && sourceMatches
        }

        return LLFeedResponse(
            market: market,
            generatedAt: Date(),
            sourceFailures: [],
            count: filtered.count,
            articles: filtered
        )
    }

    func fetchActiveWeatherAlert(market: String) async throws -> LLWeatherAlertResponse {
        LLWeatherAlertResponse(
            market: market,
            hasActiveSevereAlert: true,
            alert: LLWeatherAlertDTO(
                id: "mock-weather-alert-001",
                event: "Severe Thunderstorm Warning",
                headline: "Severe Thunderstorm Warning in effect",
                severity: "severe",
                startsAt: Date().addingTimeInterval(-900),
                expiresAt: Date().addingTimeInterval(3_600),
                detailsURL: URL(string: "https://example.com/weather-alert")
            ),
            updatedAt: Date()
        )
    }

    func fetchLiveStreams(market: String) async throws -> LLLiveStreamsResponse {
        let stations = Self.liveStations.filter { $0.market == market }
        return LLLiveStreamsResponse(
            market: market,
            updatedAt: Date(),
            count: stations.count,
            stations: stations
        )
    }

    private static let sources: [LLSourceDTO] = [
        LLSourceDTO(
            id: "ketv",
            name: "KETV",
            kind: "tv",
            market: "omaha",
            siteURL: URL(string: "https://www.ketv.com")!
        ),
        LLSourceDTO(
            id: "wowt",
            name: "WOWT",
            kind: "tv",
            market: "omaha",
            siteURL: URL(string: "https://www.wowt.com")!
        ),
        LLSourceDTO(
            id: "omaha-world-herald",
            name: "Omaha World-Herald",
            kind: "newspaper",
            market: "omaha",
            siteURL: URL(string: "https://omaha.com")!
        ),
        LLSourceDTO(
            id: "nebraska-examiner",
            name: "Nebraska Examiner",
            kind: "digital",
            market: "omaha",
            siteURL: URL(string: "https://nebraskaexaminer.com")!
        ),
        LLSourceDTO(
            id: "flatwater-free-press",
            name: "Flatwater Free Press",
            kind: "digital",
            market: "omaha",
            siteURL: URL(string: "https://flatwaterfreepress.org")!
        )
    ]

    private static let articles: [LLArticleDTO] = {
        let now = Date()

        return [
            LLArticleDTO(
                id: "mock-001",
                title: "City council advances riverfront safety plan",
                summary: "The proposal includes lighting upgrades and pedestrian improvements along key stretches of the riverfront.",
                url: URL(string: "https://example.com/mock-001")!,
                source: "KETV",
                sourceID: "ketv",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-900),
                category: "breaking",
                imageURL: URL(string: "https://images.unsplash.com/photo-1477959858617-67f85cf4f1df")
            ),
            LLArticleDTO(
                id: "mock-002",
                title: "Weekend storm chance rises across eastern Nebraska",
                summary: "Forecasters expect scattered evening thunderstorms with gusty winds and brief heavy rain.",
                url: URL(string: "https://example.com/mock-002")!,
                source: "WOWT",
                sourceID: "wowt",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-1800),
                category: "weather",
                imageURL: URL(string: "https://images.unsplash.com/photo-1534274988757-a28bf1a57c17")
            ),
            LLArticleDTO(
                id: "mock-003",
                title: "Creighton secures comeback win in conference opener",
                summary: "A late second-half rally lifted the Bluejays in front of a sold-out home crowd.",
                url: URL(string: "https://example.com/mock-003")!,
                source: "Omaha World-Herald",
                sourceID: "omaha-world-herald",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-2700),
                category: "sports",
                imageURL: URL(string: "https://images.unsplash.com/photo-1461896836934-ffe607ba8211")
            ),
            LLArticleDTO(
                id: "mock-004",
                title: "Legislators debate property tax relief package",
                summary: "State senators heard testimony on a package that would phase in targeted relief over three years.",
                url: URL(string: "https://example.com/mock-004")!,
                source: "Nebraska Examiner",
                sourceID: "nebraska-examiner",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-3600),
                category: "politics",
                imageURL: URL(string: "https://images.unsplash.com/photo-1529107386315-e1a2ed48a620")
            ),
            LLArticleDTO(
                id: "mock-005",
                title: "New startup hub opens in downtown Omaha",
                summary: "The shared workspace is aimed at early-stage founders and includes mentorship programming.",
                url: URL(string: "https://example.com/mock-005")!,
                source: "Flatwater Free Press",
                sourceID: "flatwater-free-press",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-4500),
                category: "business",
                imageURL: URL(string: "https://images.unsplash.com/photo-1497366811353-6870744d04b2")
            ),
            LLArticleDTO(
                id: "mock-006",
                title: "Police announce arrest in midtown burglary case",
                summary: "Investigators credited neighborhood camera footage with helping identify the suspect.",
                url: URL(string: "https://example.com/mock-006")!,
                source: "KETV",
                sourceID: "ketv",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-5400),
                category: "crime",
                imageURL: URL(string: "https://images.unsplash.com/photo-1494905998402-395d579af36f")
            ),
            LLArticleDTO(
                id: "mock-007",
                title: "Jazz and murals festival returns to Benson",
                summary: "Organizers announced three outdoor stages, local food vendors, and expanded family programming.",
                url: URL(string: "https://example.com/mock-007")!,
                source: "Omaha World-Herald",
                sourceID: "omaha-world-herald",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-6300),
                category: "arts-events",
                imageURL: URL(string: "https://images.unsplash.com/photo-1514525253161-7a46d19cd819")
            ),
            LLArticleDTO(
                id: "mock-008",
                title: "Airport reports steady spring travel growth",
                summary: "Passenger volume rose year-over-year, driven by holiday travel and added direct routes.",
                url: URL(string: "https://example.com/mock-008")!,
                source: "WOWT",
                sourceID: "wowt",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-7200),
                category: "business",
                imageURL: URL(string: "https://images.unsplash.com/photo-1436491865332-7a61a109cc05")
            ),
            LLArticleDTO(
                id: "mock-009",
                title: "Severe weather drill scheduled for county schools",
                summary: "District officials said the exercise is part of a broader emergency preparedness update.",
                url: URL(string: "https://example.com/mock-009")!,
                source: "Nebraska Examiner",
                sourceID: "nebraska-examiner",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-8100),
                category: "weather",
                imageURL: URL(string: "https://images.unsplash.com/photo-1504608524841-42fe6f032b4b")
            ),
            LLArticleDTO(
                id: "mock-010",
                title: "Youth soccer complex receives expansion funding",
                summary: "The city approved funding for additional fields and upgraded lighting at the sports complex.",
                url: URL(string: "https://example.com/mock-010")!,
                source: "Flatwater Free Press",
                sourceID: "flatwater-free-press",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-9000),
                category: "sports",
                imageURL: URL(string: "https://images.unsplash.com/photo-1574629810360-7efbbe195018")
            ),
            LLArticleDTO(
                id: "mock-011",
                title: "Downtown transit lane pilot enters final review",
                summary: "Transportation planners presented updated ridership and travel-time data from the pilot.",
                url: URL(string: "https://example.com/mock-011")!,
                source: "WOWT",
                sourceID: "wowt",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-9900),
                category: "politics",
                imageURL: URL(string: "https://images.unsplash.com/photo-1474487548417-781cb71495f3")
            ),
            LLArticleDTO(
                id: "mock-012",
                title: "Community theater announces summer lineup",
                summary: "The season includes new local productions, workshops, and discounted student tickets.",
                url: URL(string: "https://example.com/mock-012")!,
                source: "KETV",
                sourceID: "ketv",
                market: "omaha",
                publishedAt: now.addingTimeInterval(-10800),
                category: "arts-events",
                imageURL: nil
            )
        ]
    }()

    private static let liveStations: [LLLiveStreamStationDTO] = [
        LLLiveStreamStationDTO(
            id: "ketv-live",
            callSign: "KETV",
            name: "ABC 7",
            market: "omaha",
            streamURL: URL(string: "https://www.ketv.com/nowcast")!,
            logoSystemImage: "play.tv",
            summary: "Live weather and breaking coverage across Omaha.",
            isLive: true
        ),
        LLLiveStreamStationDTO(
            id: "wowt-live",
            callSign: "WOWT",
            name: "NBC 6",
            market: "omaha",
            streamURL: URL(string: "https://www.wowt.com/livestream/")!,
            logoSystemImage: "dot.radiowaves.left.and.right",
            summary: "Storm tracker updates and local severe weather coverage.",
            isLive: true
        ),
        LLLiveStreamStationDTO(
            id: "kmtv-live",
            callSign: "KMTV",
            name: "3 News Now",
            market: "omaha",
            streamURL: URL(string: "https://www.3newsnow.com/live")!,
            logoSystemImage: "video",
            summary: "Weather center live stream and metro updates.",
            isLive: true
        ),
        LLLiveStreamStationDTO(
            id: "fox42-live",
            callSign: "FOX42",
            name: "KPTM",
            market: "omaha",
            streamURL: URL(string: "https://fox42kptm.com/watch")!,
            logoSystemImage: "antenna.radiowaves.left.and.right",
            summary: "Local weather coverage and severe alert reporting.",
            isLive: true
        )
    ]
}
