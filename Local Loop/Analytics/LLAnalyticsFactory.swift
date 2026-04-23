import Foundation

enum LLAnalyticsFactory {
    static func makeDefault() -> any AnalyticsClient {
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return NoopAnalyticsClient()
        }

        return FirebaseAnalyticsClient()
    }
}
