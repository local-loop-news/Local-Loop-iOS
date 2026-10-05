import Foundation
import Observation
import RevenueCat

@MainActor
@Observable
final class SupportStore {
    private let defaults: UserDefaults
    private let analytics: any AnalyticsClient
    private let purchasing: any SupportPurchasing

    private(set) var donationProducts: [SupportProduct] = []
    private(set) var subscriptionProducts: [SupportProduct] = []
    private(set) var hasActiveSubscription: Bool
    private(set) var isLoadingProducts = false
    private(set) var isRefreshingSubscriptionStatus = false
    private(set) var isRestoringPurchases = false
    var purchaseInFlightProductID: String?
    @ObservationIgnored private var subscriberUpdatesTask: Task<Void, Never>?

    init(
        defaults: UserDefaults = .standard,
        analytics: (any AnalyticsClient)? = nil,
        purchasing: (any SupportPurchasing)? = nil
    ) {
        self.defaults = defaults
        self.analytics = analytics ?? AnalyticsFactory.makeDefault()
        self.purchasing = purchasing ?? RevenueCatSupportPurchasing()
        // Launch-time seed only. RevenueCat is the source of truth once loaded.
        hasActiveSubscription = defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription)
    }

    deinit {
        subscriberUpdatesTask?.cancel()
    }

    func loadProducts() async {
        guard !isLoadingProducts else { return }

        isLoadingProducts = true
        defer { isLoadingProducts = false }

        do {
            let products = try await purchasing.fetchProducts()

            donationProducts = products
                .filter { $0.kind == .donation }
                .sorted { $0.price < $1.price }

            subscriptionProducts = products
                .filter { $0.kind == .subscription }
                .sorted { $0.price < $1.price }
        } catch {
            donationProducts = []
            subscriptionProducts = []

            analytics.track(
                .supportPurchaseFailed(
                    productID: "products_load",
                    productType: "catalog",
                    errorType: analyticsErrorType(for: error)
                )
            )
        }
    }

    func refreshSubscriptionStatus() async {
        guard !isRefreshingSubscriptionStatus else { return }

        isRefreshingSubscriptionStatus = true
        defer { isRefreshingSubscriptionStatus = false }

        // On failure keep the last known state rather than revoking it while offline.
        guard let isSubscriber = try? await purchasing.currentSubscriberStatus() else { return }
        updateSubscriptionState(isSubscriber)
    }

    func purchase(_ product: SupportProduct) async -> SupportPurchaseResult {
        guard purchaseInFlightProductID == nil, !isRestoringPurchases else {
            return .failed
        }

        let productType = analyticsProductType(for: product)

        purchaseInFlightProductID = product.productID
        analytics.track(.supportPurchaseStarted(productID: product.productID, productType: productType))

        defer {
            purchaseInFlightProductID = nil
        }

        do {
            switch try await purchasing.purchase(productID: product.productID) {
            case let .purchased(isSubscriber):
                updateSubscriptionState(isSubscriber)
                analytics.track(.supportPurchaseSucceeded(productID: product.productID, productType: productType))
                return .success
            case .cancelled:
                analytics.track(.supportPurchaseCancelled(productID: product.productID, productType: productType))
                return .cancelled
            case .pending:
                return .pending
            }
        } catch {
            analytics.track(
                .supportPurchaseFailed(
                    productID: product.productID,
                    productType: productType,
                    errorType: analyticsErrorType(for: error)
                )
            )
            return .failed
        }
    }

    func restorePurchases() async -> SupportRestoreResult {
        guard purchaseInFlightProductID == nil, !isRestoringPurchases else {
            return .failed
        }

        isRestoringPurchases = true
        analytics.track(.supportRestoreStarted)

        defer {
            isRestoringPurchases = false
        }

        do {
            let isSubscriber = try await purchasing.restore()
            updateSubscriptionState(isSubscriber)

            analytics.track(.supportRestoreSucceeded(hasActiveSubscription: isSubscriber))
            return isSubscriber ? .restored : .noActiveSubscription
        } catch {
            analytics.track(.supportRestoreFailed(errorType: analyticsErrorType(for: error)))
            return .failed
        }
    }

    func startObservingCustomerInfoUpdatesIfNeeded() {
        guard subscriberUpdatesTask == nil else { return }

        let updates = purchasing.subscriberStatusUpdates()
        subscriberUpdatesTask = Task { [weak self] in
            for await isSubscriber in updates {
                guard let self else { return }
                self.updateSubscriptionState(isSubscriber)
            }
        }
    }

    private func updateSubscriptionState(_ isActive: Bool) {
        hasActiveSubscription = isActive
        defaults.set(isActive, forKey: SettingsKeys.hasActiveSupportSubscription)
    }

    private func analyticsProductType(for product: SupportProduct) -> String {
        switch product.kind {
        case .donation:
            return "donation"
        case .subscription:
            return "subscription"
        case .unknown:
            return "unknown"
        }
    }

    private func analyticsErrorType(for error: Error) -> String {
        if let error = error as? SupportPurchasingError {
            return error.analyticsCode
        }
        let nsError = error as NSError
        return "\(nsError.domain)_\(nsError.code)"
    }
}

enum SupportPurchaseResult {
    case success
    case pending
    case cancelled
    case failed
}

enum SupportRestoreResult {
    case restored
    case noActiveSubscription
    case failed
}

extension SupportStore {
    static let donationSmallProductID = "small_donation"
    static let donationMediumProductID = "medium_donation"
    static let donationLargeProductID = "large_donation"
    static let supportMonthlyProductID = "support_monthly"

    static let donationProductIDs: Set<String> = [
        donationSmallProductID,
        donationMediumProductID,
        donationLargeProductID,
    ]

    static let subscriptionProductIDs: Set<String> = [
        supportMonthlyProductID,
    ]

    static let allProductIDs: Set<String> = donationProductIDs.union(subscriptionProductIDs)
}
