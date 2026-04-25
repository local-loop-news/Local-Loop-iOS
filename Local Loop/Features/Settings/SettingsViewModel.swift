import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let analytics: any AnalyticsClient

    var textSize: TextSizeOption
    var appearance: AppearanceOption
    var openLinksBehavior: LinkOpenBehavior
    var refreshInterval: RefreshIntervalOption
    var showImages: Bool
    let appVersionLabel: String

    init(
        defaults: UserDefaults = .standard,
        bundle: Bundle = .main,
        analytics: (any AnalyticsClient)? = nil
    ) {
        self.defaults = defaults
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()

        let storedTextSize = defaults.string(forKey: SettingsKeys.textSize)
        textSize = TextSizeOption(rawValue: storedTextSize ?? "") ?? .medium

        let storedAppearance = defaults.string(forKey: SettingsKeys.appearance)
        appearance = AppearanceOption(rawValue: storedAppearance ?? "") ?? .system

        let storedOpenLinksBehavior = defaults.string(forKey: SettingsKeys.openLinksBehavior)
        openLinksBehavior = LinkOpenBehavior(rawValue: storedOpenLinksBehavior ?? "") ?? .inAppBrowser

        let storedRefreshInterval = defaults.integer(forKey: SettingsKeys.refreshIntervalMinutes)
        refreshInterval = RefreshIntervalOption(rawValue: storedRefreshInterval) ?? .every30Minutes

        if defaults.object(forKey: SettingsKeys.showImages) == nil {
            showImages = true
        } else {
            showImages = defaults.bool(forKey: SettingsKeys.showImages)
        }

        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        appVersionLabel = "\(version) (\(build))"
    }

    func setTextSize(_ option: TextSizeOption) {
        textSize = option
        defaults.set(option.rawValue, forKey: SettingsKeys.textSize)
        analytics.track(.settingChanged(name: AnalyticsUserPropertyKey.textSize.rawValue, value: option.rawValue))
        analytics.setUserProperty(option.rawValue, for: .textSize)
    }

    func setAppearance(_ option: AppearanceOption) {
        appearance = option
        defaults.set(option.rawValue, forKey: SettingsKeys.appearance)
        analytics.track(.settingChanged(name: AnalyticsUserPropertyKey.appearance.rawValue, value: option.rawValue))
        analytics.setUserProperty(option.rawValue, for: .appearance)
    }

    func setOpenLinksBehavior(_ behavior: LinkOpenBehavior) {
        openLinksBehavior = behavior
        defaults.set(behavior.rawValue, forKey: SettingsKeys.openLinksBehavior)
        analytics.track(
            .settingChanged(
                name: AnalyticsUserPropertyKey.openLinksBehavior.rawValue,
                value: behavior.rawValue
            )
        )
        analytics.setUserProperty(behavior.rawValue, for: .openLinksBehavior)
    }

    func setRefreshInterval(_ option: RefreshIntervalOption) {
        refreshInterval = option
        defaults.set(option.rawValue, forKey: SettingsKeys.refreshIntervalMinutes)
        analytics.track(
            .settingChanged(
                name: AnalyticsUserPropertyKey.refreshIntervalMinutes.rawValue,
                value: String(option.rawValue)
            )
        )
        analytics.setUserProperty(String(option.rawValue), for: .refreshIntervalMinutes)
    }

    func setShowImages(_ isEnabled: Bool) {
        showImages = isEnabled
        defaults.set(isEnabled, forKey: SettingsKeys.showImages)
        let value = isEnabled ? "true" : "false"
        analytics.track(
            .settingChanged(
                name: AnalyticsUserPropertyKey.showImages.rawValue,
                value: value
            )
        )
        analytics.setUserProperty(value, for: .showImages)
    }

    func trackSupportCTAViewed(state: String) {
        analytics.track(.supportCTAViewed(state: state))
    }

    func trackSupportCTATapped(state: String, action: String) {
        analytics.track(.supportCTATapped(state: state, action: action))
    }
}
