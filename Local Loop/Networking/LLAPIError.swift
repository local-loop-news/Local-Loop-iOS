import Foundation

enum LLAPIError: LocalizedError {
    case invalidURL(path: String)
    case transport(Error)
    case invalidResponse
    case badStatusCode(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case let .invalidURL(path):
            return "Unable to build URL for path: \(path)"
        case let .transport(error):
            return "Network request failed: \(error.localizedDescription)"
        case .invalidResponse:
            return "Server returned an invalid response"
        case let .badStatusCode(code):
            return "Server returned status code \(code)"
        case let .decoding(error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}
