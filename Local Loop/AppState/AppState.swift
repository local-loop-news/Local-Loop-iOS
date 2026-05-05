import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class AppNavigationStore {
    var selectedTab: AppTab = .feed
}

@MainActor
@Observable
final class AppState {
    let navigation = AppNavigationStore()
    let market = MarketStore()
    let weatherAlerts = WeatherAlertStore()
    let support = SupportStore()
}
