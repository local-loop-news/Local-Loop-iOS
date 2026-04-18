import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    @ObservationIgnored private let defaults: UserDefaults

    var textSize: TextSizeOption
    var appearance: AppearanceOption
    var openLinksBehavior: LinkOpenBehavior
    var refreshInterval: RefreshIntervalOption
    var showImages: Bool
    let appVersionLabel: String

    init(defaults: UserDefaults = .standard, bundle: Bundle = .main) {
        self.defaults = defaults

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
    }

    func setAppearance(_ option: AppearanceOption) {
        appearance = option
        defaults.set(option.rawValue, forKey: SettingsKeys.appearance)
    }

    func setOpenLinksBehavior(_ behavior: LinkOpenBehavior) {
        openLinksBehavior = behavior
        defaults.set(behavior.rawValue, forKey: SettingsKeys.openLinksBehavior)
    }

    func setRefreshInterval(_ option: RefreshIntervalOption) {
        refreshInterval = option
        defaults.set(option.rawValue, forKey: SettingsKeys.refreshIntervalMinutes)
    }

    func setShowImages(_ isEnabled: Bool) {
        showImages = isEnabled
        defaults.set(isEnabled, forKey: SettingsKeys.showImages)
    }
}
