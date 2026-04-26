import Foundation
import Observation

@MainActor
@Observable
final class LLWeatherAlertStore {
    @ObservationIgnored private let backendService: any LLBackendService
    @ObservationIgnored private let analytics: any AnalyticsClient

    var activeAlert: LLWeatherAlertDTO?
    var hasActiveSevereAlert = false
    var isLoading = false
    var lastUpdatedAt: Date?

    init(
        backendService: (any LLBackendService)? = nil,
        analytics: (any AnalyticsClient)? = nil
    ) {
        self.backendService = backendService ?? LLBackendServiceFactory.makeDefault()
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()
    }

    func refresh(marketID: String, trigger: LLWeatherAlertRefreshTrigger) async {
        if isLoading {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await backendService.fetchActiveWeatherAlert(market: marketID)
            let wasActive = hasActiveSevereAlert
            let previousAlertID = activeAlert?.id

            hasActiveSevereAlert = response.hasActiveSevereAlert
            activeAlert = response.alert
            lastUpdatedAt = response.updatedAt ?? Date()

            if response.hasActiveSevereAlert,
                !wasActive || previousAlertID != response.alert?.id
            {
                analytics.track(.weatherAlertButtonShown(marketID: marketID, trigger: trigger.rawValue))
            }
        } catch {
            // Keep current state on failure to avoid alert flicker.
        }
    }
}

enum LLWeatherAlertRefreshTrigger: String {
    case feedInitialLoad = "feed_initial_load"
    case pullToRefresh = "pull_to_refresh"
    case appForegroundResume = "app_foreground_resume"
}
