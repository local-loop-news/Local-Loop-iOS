import Foundation

/// In-memory `SupportPurchasing` for previews and unit tests.
@MainActor
final class MockSupportPurchasing: SupportPurchasing {
    var products: [SupportProduct]
    var productsError: Error?
    var purchaseResult: Result<SupportPurchaseOutcome, Error> = .success(.purchased(isSubscriber: false))
    var restoreResult: Result<Bool, Error> = .success(false)
    var statusResult: Result<Bool, Error> = .success(false)
    /// Artificial delay so previews can show in-flight states.
    var latency: Duration?

    private(set) var purchasedProductIDs: [String] = []
    private var updateContinuation: AsyncStream<Bool>.Continuation?

    init(products: [SupportProduct] = MockSupportPurchasing.sampleProducts) {
        self.products = products
    }

    func fetchProducts() async throws -> [SupportProduct] {
        try await wait()
        if let productsError { throw productsError }
        return products
    }

    func purchase(productID: String) async throws -> SupportPurchaseOutcome {
        try await wait()
        purchasedProductIDs.append(productID)
        return try purchaseResult.get()
    }

    func restore() async throws -> Bool {
        try await wait()
        return try restoreResult.get()
    }

    func currentSubscriberStatus() async throws -> Bool {
        try await statusResult.get()
    }

    func subscriberStatusUpdates() -> AsyncStream<Bool> {
        AsyncStream { continuation in
            updateContinuation = continuation
        }
    }

    /// Simulates a `customerInfoStream` emission.
    func emitSubscriberStatus(_ isSubscriber: Bool) {
        updateContinuation?.yield(isSubscriber)
    }

    private func wait() async throws {
        if let latency { try await Task.sleep(for: latency) }
    }

    static let sampleProducts: [SupportProduct] = [
        SupportProduct(
            productID: SupportStore.donationSmallProductID, kind: .donation,
            displayName: "Small Donation", displayDescription: "A small thank-you.",
            displayPrice: "$2.99", price: 2.99
        ),
        SupportProduct(
            productID: SupportStore.donationMediumProductID, kind: .donation,
            displayName: "Medium Donation", displayDescription: "A medium thank-you.",
            displayPrice: "$9.99", price: 9.99
        ),
        SupportProduct(
            productID: SupportStore.donationLargeProductID, kind: .donation,
            displayName: "Large Donation", displayDescription: "A large thank-you.",
            displayPrice: "$24.99", price: 24.99
        ),
        SupportProduct(
            productID: SupportStore.supportMonthlyProductID, kind: .subscription,
            displayName: "Monthly Support", displayDescription: "Support Local Loop every month.",
            displayPrice: "$4.99", price: 4.99
        ),
    ]
}
