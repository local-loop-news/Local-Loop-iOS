import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class LLAppNavigationStore {
    var selectedTab: AppTab = .feed
}

@MainActor
@Observable
final class LLAppState {
    let navigation = LLAppNavigationStore()
    let market = LLMarketStore()
    let weatherAlerts = LLWeatherAlertStore()
}
