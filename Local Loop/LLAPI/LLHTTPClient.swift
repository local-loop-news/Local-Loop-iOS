import Foundation

struct LLHTTPClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func get<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LLAPIError.transport(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLAPIError.invalidResponse
        }

        guard 200 ... 299 ~= httpResponse.statusCode else {
            throw LLAPIError.badStatusCode(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw LLAPIError.decoding(error)
        }
    }
}
