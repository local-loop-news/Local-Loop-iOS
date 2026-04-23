import Foundation

struct NoopAnalyticsClient: AnalyticsClient {
    func track(_ event: AnalyticsEvent) {}

    func setUserProperty(_ value: String?, for key: AnalyticsUserPropertyKey) {}
}
