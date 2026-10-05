import Foundation
import RevenueCat

/// App-level description of a purchasable support option.
/// RevenueCat's `Package` and `CustomerInfo` can't be constructed in tests or
/// previews, so the store works with these value types instead.
struct SupportProduct: Identifiable, Equatable {
    enum Kind: Equatable {
        case donation
        case subscription
        case unknown
    }

    let productID: String
    let kind: Kind
    let displayName: String
    let displayDescription: String
    let displayPrice: String
    let price: Decimal

    var id: String { productID }
}

enum SupportPurchaseOutcome: Equatable {
    case purchased(isSubscriber: Bool)
    case cancelled
    case pending
}

/// Error surfaced by `SupportPurchasing` implementations when they can't classify a failure further.
struct SupportPurchasingError: Error {
    let analyticsCode: String
}

@MainActor
protocol SupportPurchasing {
    /// Products in the current offering.
    func fetchProducts() async throws -> [SupportProduct]
    func purchase(productID: String) async throws -> SupportPurchaseOutcome
    /// Restores purchases and returns whether the supporter entitlement is active.
    func restore() async throws -> Bool
    /// Returns whether the supporter entitlement is currently active.
    func currentSubscriberStatus() async throws -> Bool
    /// Emits the subscriber status whenever it may have changed.
    func subscriberStatusUpdates() -> AsyncStream<Bool>
}

/// Live implementation backed by the RevenueCat SDK.
/// `Purchases.shared` is only touched when a method is called, so constructing this
/// before `Purchases.configure` is safe.
@MainActor
final class RevenueCatSupportPurchasing: SupportPurchasing {
    private var packagesByProductID: [String: Package] = [:]

    func fetchProducts() async throws -> [SupportProduct] {
        let offerings = try await Purchases.shared.offerings()
        let packages = offerings.current?.availablePackages ?? []
        packagesByProductID = Dictionary(
            packages.map { ($0.storeProduct.productIdentifier, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        return packages.map { package in
            let product = package.storeProduct
            return SupportProduct(
                productID: product.productIdentifier,
                kind: Self.kind(for: product.productType),
                displayName: product.localizedTitle,
                displayDescription: product.localizedDescription,
                displayPrice: product.localizedPriceString,
                price: product.price
            )
        }
    }

    func purchase(productID: String) async throws -> SupportPurchaseOutcome {
        guard let package = packagesByProductID[productID] else {
            throw SupportPurchasingError(analyticsCode: "product_not_loaded")
        }

        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled {
                return .cancelled
            }
            return .purchased(isSubscriber: Self.isSubscriber(result.customerInfo))
        } catch {
            switch ErrorCode(rawValue: (error as NSError).code) {
            case .purchaseCancelledError:
                return .cancelled
            case .paymentPendingError:
                return .pending
            default:
                throw error
            }
        }
    }

    func restore() async throws -> Bool {
        Self.isSubscriber(try await Purchases.shared.restorePurchases())
    }

    func currentSubscriberStatus() async throws -> Bool {
        Self.isSubscriber(try await Purchases.shared.customerInfo())
    }

    func subscriberStatusUpdates() -> AsyncStream<Bool> {
        let updates = Purchases.shared.customerInfoStream
        return AsyncStream { continuation in
            let task = Task {
                for await customerInfo in updates {
                    continuation.yield(Self.isSubscriber(customerInfo))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private static func isSubscriber(_ customerInfo: CustomerInfo) -> Bool {
        customerInfo.entitlements[RevenueCatConfig.entitlementID]?.isActive == true
    }

    private static func kind(for type: StoreProduct.ProductType) -> SupportProduct.Kind {
        switch type {
        case .consumable:
            return .donation
        case .autoRenewableSubscription:
            return .subscription
        default:
            return .unknown
        }
    }
}
