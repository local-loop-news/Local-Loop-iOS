import Foundation
import SwiftUI

struct LLHealthResponse: Decodable {
    let status: String
    let redis: String
    let lastGeneratedAt: Date?
}

struct LLSourcesResponse: Decodable {
    let market: String
    let sources: [LLSourceDTO]
}

struct LLSourceDTO: Decodable, Identifiable {
    let id: String
    let name: String
    let kind: String
    let market: String
    let siteURL: URL

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case kind
        case market
        case siteURL = "siteUrl"
    }
}

extension LLSourceDTO {
    var sourceColor: Color {
        LLSourceColor.color(for: id)
    }
}

struct LLSourceHealthResponse: Decodable {
    let market: String
    let count: Int
    let health: [LLSourceHealthDTO]
}

struct LLSourceHealthDTO: Decodable {
    let sourceID: String
    let sourceName: String
    let kind: String
    let lastSuccessAt: Date?
    let lastFailureAt: Date?
    let consecutiveFailures: Int
    let lastError: String?

    enum CodingKeys: String, CodingKey {
        case sourceID = "sourceId"
        case sourceName
        case kind
        case lastSuccessAt
        case lastFailureAt
        case consecutiveFailures
        case lastError
    }
}

struct LLFeedResponse: Decodable {
    let market: String
    let generatedAt: Date
    let sourceFailures: [String]
    let count: Int
    let articles: [LLArticleDTO]
}

struct LLWeatherAlertResponse: Decodable {
    let market: String
    let hasActiveSevereAlert: Bool
    let alert: LLWeatherAlertDTO?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case market
        case hasActiveSevereAlert
        case alert
        case updatedAt
    }
}

struct LLWeatherAlertDTO: Decodable, Identifiable {
    let id: String
    let event: String
    let headline: String
    let severity: String
    let startsAt: Date?
    let expiresAt: Date?
    let detailsURL: URL?

    enum CodingKeys: String, CodingKey {
        case id
        case event
        case headline
        case severity
        case startsAt
        case expiresAt
        case detailsURL = "detailsUrl"
    }
}

struct LLLiveStreamsResponse: Decodable {
    let market: String
    let updatedAt: Date
    let count: Int
    let stations: [LLLiveStreamStationDTO]
}

struct LLLiveStreamStationDTO: Decodable, Identifiable {
    let id: String
    let callSign: String
    let name: String
    let market: String
    let streamURL: URL
    let logoSystemImage: String?
    let summary: String?
    let isLive: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case callSign
        case name
        case market
        case streamURL = "streamUrl"
        case logoSystemImage
        case summary
        case isLive
    }
}

struct LLArticleDTO: Decodable, Identifiable {
    let id: String
    let title: String
    let summary: String
    let url: URL
    let source: String
    let sourceID: String
    let market: String
    let publishedAt: Date
    let category: String
    let imageURL: URL?

    init(
        id: String,
        title: String,
        summary: String,
        url: URL,
        source: String,
        sourceID: String,
        market: String,
        publishedAt: Date,
        category: String,
        imageURL: URL?
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.url = url
        self.source = source
        self.sourceID = sourceID
        self.market = market
        self.publishedAt = publishedAt
        self.category = category
        self.imageURL = imageURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        summary = try container.decode(String.self, forKey: .summary)
        url = try container.decode(URL.self, forKey: .url)
        source = try container.decode(String.self, forKey: .source)
        sourceID = try container.decode(String.self, forKey: .sourceID)
        market = try container.decode(String.self, forKey: .market)
        publishedAt = try container.decode(Date.self, forKey: .publishedAt)
        category = try container.decode(String.self, forKey: .category)

        if let imageURLString = try container.decodeIfPresent(String.self, forKey: .imageURL) {
            imageURL = URL(string: imageURLString)
        } else {
            imageURL = nil
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case summary
        case url
        case source
        case sourceID = "sourceId"
        case market
        case publishedAt
        case category
        case imageURL = "imageUrl"
    }
}
