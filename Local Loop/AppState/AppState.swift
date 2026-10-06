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
    let toast = ToastCenter()
    let support: SupportStore

    init(support: SupportStore? = nil) {
        self.support = support ?? SupportStore()
    }

    /// App state for previews. Uses a mock purchasing backend so previews never touch RevenueCat.
    static func preview() -> AppState {
        AppState(support: SupportStore(purchasing: MockSupportPurchasing()))
    }
}
