import Foundation

enum LLAPIConfig {
    #if DEBUG
    static let baseURL = URL(string: "http://127.0.0.1:3000")!
    #else
    static let baseURL = URL(string: "https://api.local-loop.app")!
    #endif
}
