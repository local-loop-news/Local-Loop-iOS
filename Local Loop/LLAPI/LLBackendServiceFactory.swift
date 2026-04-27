import Foundation

enum LLBackendServiceFactory {
    static let shared = makeDefault()

    static func makeDefault() -> any LLBackendService {
#if DEBUG
        let rawValue = UserDefaults.standard.string(forKey: SettingsKeys.debugEnvironment)
            ?? DebugEnvironmentOption.local.rawValue

        switch DebugEnvironmentOption(rawValue: rawValue) ?? .local {
        case .local:
            return LLAPIClient()
        case .mock:
            return LLMockBackendService()
        }
#else
        return LLAPIClient()
#endif
    }
}
