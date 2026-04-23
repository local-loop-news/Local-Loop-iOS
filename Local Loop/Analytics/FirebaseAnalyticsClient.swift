import FirebaseAnalytics
import Foundation

struct FirebaseAnalyticsClient: AnalyticsClient {
    func track(_ event: AnalyticsEvent) {
        Analytics.logEvent(event.name, parameters: event.parameters)
    }

    func setUserProperty(_ value: String?, for key: AnalyticsUserPropertyKey) {
        Analytics.setUserProperty(value, forName: key.rawValue)
    }
}
