import Foundation

/// RevenueCat configuration.
///
/// Both keys are public SDK keys and are safe to ship in the app.
/// The Test Store key crashes Release builds on purpose, so Debug and Release
/// must always use different keys.
enum RevenueCatConfig {
    #if DEBUG
    static let apiKey = "test_rgDrzqcDRHTXzMWQsqGqPoOyFqH"
    #else
    static let apiKey = "appl_IcAMSLUGibxpKgSiQMMCHiBxqoM"
    #endif

    /// Entitlement granted by the monthly support subscription.
    /// Donations are consumables and intentionally grant no entitlement.
    static let entitlementID = "supporter"
}
