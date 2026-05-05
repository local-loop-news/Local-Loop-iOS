import Foundation

enum LLAPIConfig {
    #if DEBUG
    static let baseURL = URL(string: "http://127.0.0.1:3000")!
    #else
    static let baseURL = URL(string: "https://local-loop-backend-production-5fc8.up.railway.app")!
    #endif
}
