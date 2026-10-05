import XCTest
@testable import Local_Loop

@MainActor
final class SupportStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var purchasing: MockSupportPurchasing!
    private var analytics: RecordingAnalyticsClient!

    private var small: SupportProduct { MockSupportPurchasing.sampleProducts[0] }
    private var medium: SupportProduct { MockSupportPurchasing.sampleProducts[1] }
    private var monthly: SupportProduct { MockSupportPurchasing.sampleProducts[3] }

    override func setUp() {
        super.setUp()
        suiteName = "SupportStoreTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        purchasing = MockSupportPurchasing()
        analytics = RecordingAnalyticsClient()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        purchasing = nil
        analytics = nil
        super.tearDown()
    }

    private func makeStore() -> SupportStore {
        SupportStore(defaults: defaults, analytics: analytics, purchasing: purchasing)
    }

    private struct TestError: Error {}

    // MARK: - Loading

    func testLoadProductsSplitsDonationsAndSubscriptionsSortedByPrice() async {
        // Deliberately shuffled to prove the store sorts by price.
        purchasing.products = [
            MockSupportPurchasing.sampleProducts[2],
            monthly,
            small,
            medium,
        ]
        let store = makeStore()

        await store.loadProducts()

        XCTAssertEqual(store.donationProducts.map(\.productID), [
            SupportStore.donationSmallProductID,
            SupportStore.donationMediumProductID,
            SupportStore.donationLargeProductID,
        ])
        XCTAssertEqual(store.subscriptionProducts.map(\.productID), [SupportStore.supportMonthlyProductID])
        XCTAssertFalse(store.isLoadingProducts)
    }

    func testLoadProductsFailureClearsProductsAndTracksFailure() async {
        let store = makeStore()
        await store.loadProducts()
        XCTAssertFalse(store.donationProducts.isEmpty)

        purchasing.productsError = TestError()
        await store.loadProducts()

        XCTAssertTrue(store.donationProducts.isEmpty)
        XCTAssertTrue(store.subscriptionProducts.isEmpty)
        XCTAssertEqual(analytics.eventNames, ["support_purchase_failed"])
    }

    func testProductsWithoutCurrentOfferingProduceEmptyLists() async {
        purchasing.products = []
        let store = makeStore()

        await store.loadProducts()

        XCTAssertTrue(store.donationProducts.isEmpty)
        XCTAssertTrue(store.subscriptionProducts.isEmpty)
    }

    // MARK: - Purchasing

    func testDonationPurchaseSucceedsWithoutGrantingSubscription() async {
        purchasing.purchaseResult = .success(.purchased(isSubscriber: false))
        let store = makeStore()

        let result = await store.purchase(medium)

        XCTAssertEqual(result, .success)
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertEqual(purchasing.purchasedProductIDs, [SupportStore.donationMediumProductID])
        XCTAssertEqual(analytics.eventNames, ["support_purchase_started", "support_purchase_succeeded"])
        XCTAssertNil(store.purchaseInFlightProductID)
    }

    func testSubscriptionPurchaseActivatesAndPersistsSubscription() async {
        purchasing.purchaseResult = .success(.purchased(isSubscriber: true))
        let store = makeStore()

        let result = await store.purchase(monthly)

        XCTAssertEqual(result, .success)
        XCTAssertTrue(store.hasActiveSubscription)
        XCTAssertTrue(defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription))
    }

    func testCancelledPurchaseTracksCancellation() async {
        purchasing.purchaseResult = .success(.cancelled)
        let store = makeStore()

        let result = await store.purchase(small)

        XCTAssertEqual(result, .cancelled)
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertEqual(analytics.eventNames, ["support_purchase_started", "support_purchase_cancelled"])
    }

    func testPendingPurchaseReturnsPendingWithoutSuccessEvent() async {
        purchasing.purchaseResult = .success(.pending)
        let store = makeStore()

        let result = await store.purchase(monthly)

        XCTAssertEqual(result, .pending)
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertEqual(analytics.eventNames, ["support_purchase_started"])
    }

    func testFailedPurchaseReturnsFailedAndTracksFailure() async {
        purchasing.purchaseResult = .failure(TestError())
        let store = makeStore()

        let result = await store.purchase(monthly)

        XCTAssertEqual(result, .failed)
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertEqual(analytics.eventNames, ["support_purchase_started", "support_purchase_failed"])
        XCTAssertNil(store.purchaseInFlightProductID)
    }

    func testPurchaseIsRejectedWhileAnotherIsInFlight() async {
        let store = makeStore()
        store.purchaseInFlightProductID = SupportStore.donationSmallProductID

        let result = await store.purchase(medium)

        XCTAssertEqual(result, .failed)
        XCTAssertTrue(purchasing.purchasedProductIDs.isEmpty)
    }

    // MARK: - Restore

    func testRestoreFindingSubscriptionActivatesIt() async {
        purchasing.restoreResult = .success(true)
        let store = makeStore()

        let result = await store.restorePurchases()

        XCTAssertEqual(result, .restored)
        XCTAssertTrue(store.hasActiveSubscription)
        XCTAssertEqual(analytics.eventNames, ["support_restore_started", "support_restore_succeeded"])
        XCTAssertFalse(store.isRestoringPurchases)
    }

    func testRestoreWithoutSubscriptionReportsNoneFoundAndClearsStaleState() async {
        defaults.set(true, forKey: SettingsKeys.hasActiveSupportSubscription)
        purchasing.restoreResult = .success(false)
        let store = makeStore()
        XCTAssertTrue(store.hasActiveSubscription)

        let result = await store.restorePurchases()

        XCTAssertEqual(result, .noActiveSubscription)
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertFalse(defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription))
    }

    func testRestoreFailureReportsFailureAndKeepsState() async {
        defaults.set(true, forKey: SettingsKeys.hasActiveSupportSubscription)
        purchasing.restoreResult = .failure(TestError())
        let store = makeStore()

        let result = await store.restorePurchases()

        XCTAssertEqual(result, .failed)
        XCTAssertTrue(store.hasActiveSubscription)
        XCTAssertEqual(analytics.eventNames, ["support_restore_started", "support_restore_failed"])
    }

    // MARK: - Entitlement state

    func testInitialStateIsSeededFromDefaults() {
        defaults.set(true, forKey: SettingsKeys.hasActiveSupportSubscription)
        XCTAssertTrue(makeStore().hasActiveSubscription)
    }

    func testRefreshUpdatesStateFromEntitlement() async {
        let store = makeStore()

        purchasing.statusResult = .success(true)
        await store.refreshSubscriptionStatus()
        XCTAssertTrue(store.hasActiveSubscription)

        purchasing.statusResult = .success(false)
        await store.refreshSubscriptionStatus()
        XCTAssertFalse(store.hasActiveSubscription)
        XCTAssertFalse(defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription))
    }

    func testRefreshFailureKeepsLastKnownState() async {
        defaults.set(true, forKey: SettingsKeys.hasActiveSupportSubscription)
        purchasing.statusResult = .failure(TestError())
        let store = makeStore()

        await store.refreshSubscriptionStatus()

        XCTAssertTrue(store.hasActiveSubscription)
    }

    func testCustomerInfoUpdatesFlowIntoSubscriptionState() async throws {
        let store = makeStore()
        store.startObservingCustomerInfoUpdatesIfNeeded()

        purchasing.emitSubscriberStatus(true)
        try await waitUntil { store.hasActiveSubscription }
        XCTAssertTrue(defaults.bool(forKey: SettingsKeys.hasActiveSupportSubscription))

        purchasing.emitSubscriberStatus(false)
        try await waitUntil { !store.hasActiveSubscription }
    }

    // MARK: - Helpers

    private func waitUntil(timeout: Duration = .seconds(2), _ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + timeout
        while !condition() {
            if ContinuousClock.now > deadline {
                XCTFail("Timed out waiting for condition")
                return
            }
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}

@MainActor
private final class RecordingAnalyticsClient: AnalyticsClient {
    private(set) var events: [AnalyticsEvent] = []
    var eventNames: [String] { events.map(\.name) }

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }

    func setUserProperty(_ value: String?, for key: AnalyticsUserPropertyKey) {}
}
