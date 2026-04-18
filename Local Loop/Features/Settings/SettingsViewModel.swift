import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    @ObservationIgnored private let defaults: UserDefaults

    var textSize: LLTextSizeOption
    var openLinksBehavior: LLLinkOpenBehavior
    var refreshInterval: LLRefreshIntervalOption
    var showImages: Bool
    let appVersionLabel: String

    init(defaults: UserDefaults = .standard, bundle: Bundle = .main) {
        self.defaults = defaults

        let storedTextSize = defaults.string(forKey: LLSettingsKeys.textSize)
        textSize = LLTextSizeOption(rawValue: storedTextSize ?? "") ?? .medium

        let storedOpenLinksBehavior = defaults.string(forKey: LLSettingsKeys.openLinksBehavior)
        openLinksBehavior = LLLinkOpenBehavior(rawValue: storedOpenLinksBehavior ?? "") ?? .inAppBrowser

        let storedRefreshInterval = defaults.integer(forKey: LLSettingsKeys.refreshIntervalMinutes)
        refreshInterval = LLRefreshIntervalOption(rawValue: storedRefreshInterval) ?? .every30Minutes

        if defaults.object(forKey: LLSettingsKeys.showImages) == nil {
            showImages = true
        } else {
            showImages = defaults.bool(forKey: LLSettingsKeys.showImages)
        }

        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        appVersionLabel = "\(version) (\(build))"
    }

    func setTextSize(_ option: LLTextSizeOption) {
        textSize = option
        defaults.set(option.rawValue, forKey: LLSettingsKeys.textSize)
    }

    func setOpenLinksBehavior(_ behavior: LLLinkOpenBehavior) {
        openLinksBehavior = behavior
        defaults.set(behavior.rawValue, forKey: LLSettingsKeys.openLinksBehavior)
    }

    func setRefreshInterval(_ option: LLRefreshIntervalOption) {
        refreshInterval = option
        defaults.set(option.rawValue, forKey: LLSettingsKeys.refreshIntervalMinutes)
    }

    func setShowImages(_ isEnabled: Bool) {
        showImages = isEnabled
        defaults.set(isEnabled, forKey: LLSettingsKeys.showImages)
    }
}
