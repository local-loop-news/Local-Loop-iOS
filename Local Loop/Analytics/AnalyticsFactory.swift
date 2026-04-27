import Foundation

enum AnalyticsFactory {
    static func makeDefault() -> any AnalyticsClient {
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return NoopAnalyticsClient()
        }

        return FirebaseAnalyticsClient()
    }
}
