import Foundation
import Observation
import StoreKit

@MainActor
@Observable
final class SupportStore {
    private let defaults: UserDefaults
    private let analytics: any AnalyticsClient

    private(set) var donationProducts: [Product] = []
    private(set) var subscriptionProducts: [Product] = []
    private(set) var hasActiveSubscription: Bool
    private(set) var isLoadingProducts = false
    private(set) var isRefreshingSubscriptionStatus = false
    private(set) var isRestoringPurchases = false
    var purchaseInFlightProductID: String?
    @ObservationIgnored private var transactionUpdatesTask: Task<Void, Never>?

    init(defaults: UserDefaults = .standard, analytics: (any AnalyticsClient)? = nil) {
        self.defaults = defaults
        self.analytics = analytics ?? AnalyticsFactory.makeDefault()
        hasActiveSubscription = defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription)
    }

    deinit {
        transactionUpdatesTask?.cancel()
    }

    func loadProducts() async {
        guard !isLoadingProducts else { return }

        isLoadingProducts = true
        defer { isLoadingProducts = false }

        do {
            let products = try await Product.products(for: Self.allProductIDs)

            donationProducts = products
                .filter { $0.type == .consumable }
                .sorted { $0.price < $1.price }

            subscriptionProducts = products
                .filter { $0.type == .autoRenewable }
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

        var foundActiveSubscription = false

        for await entitlement in Transaction.currentEntitlements {
            guard case let .verified(transaction) = entitlement else {
                continue
            }

            guard Self.subscriptionProductIDs.contains(transaction.productID) else {
                continue
            }

            if transaction.revocationDate == nil, transaction.expirationDate.map({ $0 > Date() }) ?? true {
                foundActiveSubscription = true
                break
            }
        }

        updateSubscriptionState(foundActiveSubscription)
    }

    func purchase(_ product: Product) async -> SupportPurchaseResult {
        guard purchaseInFlightProductID == nil, !isRestoringPurchases else {
            return .failed
        }

        purchaseInFlightProductID = product.id
        analytics.track(
            .supportPurchaseStarted(
                productID: product.id,
                productType: analyticsProductType(for: product)
            )
        )

        defer {
            purchaseInFlightProductID = nil
        }

        do {
            let result = try await product.purchase()

            switch result {
            case let .success(.verified(transaction)):
                await transaction.finish()

                if product.type == .autoRenewable {
                    updateSubscriptionState(true)
                }

                analytics.track(
                    .supportPurchaseSucceeded(
                        productID: product.id,
                        productType: analyticsProductType(for: product)
                    )
                )

                return .success
            case let .success(.unverified(_, verificationError)):
                analytics.track(
                    .supportPurchaseFailed(
                        productID: product.id,
                        productType: analyticsProductType(for: product),
                        errorType: analyticsErrorType(for: verificationError)
                    )
                )
                return .failed
            case .pending:
                return .pending
            case .userCancelled:
                analytics.track(
                    .supportPurchaseCancelled(
                        productID: product.id,
                        productType: analyticsProductType(for: product)
                    )
                )
                return .cancelled
            @unknown default:
                analytics.track(
                    .supportPurchaseFailed(
                        productID: product.id,
                        productType: analyticsProductType(for: product),
                        errorType: "unknown"
                    )
                )
                return .failed
            }
        } catch {
            analytics.track(
                .supportPurchaseFailed(
                    productID: product.id,
                    productType: analyticsProductType(for: product),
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
            try await AppStore.sync()
            await refreshSubscriptionStatus()

            analytics.track(.supportRestoreSucceeded(hasActiveSubscription: hasActiveSubscription))
            return hasActiveSubscription ? .restored : .noActiveSubscription
        } catch {
            analytics.track(.supportRestoreFailed(errorType: analyticsErrorType(for: error)))
            return .failed
        }
    }

    private func updateSubscriptionState(_ isActive: Bool) {
        hasActiveSubscription = isActive
        defaults.set(isActive, forKey: SettingsKeys.hasActiveSupportSubscription)
    }

    func startObservingTransactionUpdatesIfNeeded() {
        guard transactionUpdatesTask == nil else { return }

        transactionUpdatesTask = Task { [weak self] in
            guard let self else { return }
            await self.observeTransactionUpdates()
        }
    }

    private func observeTransactionUpdates() async {
        for await update in Transaction.updates {
            guard case let .verified(transaction) = update else {
                continue
            }

            await transaction.finish()

            if Self.subscriptionProductIDs.contains(transaction.productID) {
                let isActive = transaction.revocationDate == nil && (transaction.expirationDate.map { $0 > Date() } ?? true)
                updateSubscriptionState(isActive)
            }
        }

        transactionUpdatesTask = nil
    }

    private func analyticsProductType(for product: Product) -> String {
        switch product.type {
        case .consumable:
            return "donation"
        case .autoRenewable:
            return "subscription"
        default:
            return "unknown"
        }
    }

    private func analyticsErrorType(for error: Error) -> String {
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
