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
