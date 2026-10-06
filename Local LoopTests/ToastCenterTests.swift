import XCTest
@testable import Local_Loop

@MainActor
final class ToastCenterTests: XCTestCase {
    private var center: ToastCenter!

    override func setUp() async throws {
        try await super.setUp()
        center = ToastCenter()
    }

    override func tearDown() async throws {
        center = nil
        try await super.tearDown()
    }

    // MARK: Showing

    func testShowSetsCurrentMessage() {
        center.show(makeMessage(title: "Thank you"))

        XCTAssertEqual(center.current?.title, "Thank you")
    }

    func testShowStartsWithNoCurrentMessage() {
        XCTAssertNil(center.current)
    }

    func testShowAppliesStyle() {
        center.show(makeMessage(title: "Saved", style: .success))

        XCTAssertEqual(center.current?.style, .success)
    }

    // MARK: Auto-dismiss

    func testCurrentClearsAutomaticallyAfterDuration() async throws {
        center.show(makeMessage(title: "Thank you", duration: .milliseconds(60)))

        try await waitUntil { self.center.current == nil }

        XCTAssertNil(center.current)
    }

    func testCurrentRemainsBeforeDurationElapses() async throws {
        center.show(makeMessage(title: "Thank you", duration: .seconds(30)))

        XCTAssertEqual(center.current?.title, "Thank you")
    }

    // MARK: Replacement

    func testSecondShowReplacesCurrentMessage() async throws {
        center.show(makeMessage(title: "First", duration: .milliseconds(60)))
        center.show(makeMessage(title: "Second", duration: .seconds(30)))

        XCTAssertEqual(center.current?.title, "Second")
    }

    func testSecondShowRestartsTimerSoFirstTimerDoesNotClearReplacement() async throws {
        center.show(makeMessage(title: "First", duration: .milliseconds(60)))
        center.show(makeMessage(title: "Second", duration: .seconds(30)))

        try await Task.sleep(for: .milliseconds(150))

        XCTAssertEqual(center.current?.title, "Second")
    }

    // MARK: Explicit dismissal

    func testDismissClearsCurrentMessage() {
        center.show(makeMessage(title: "Thank you", duration: .seconds(30)))
        center.dismiss()

        XCTAssertNil(center.current)
    }

    func testDismissOnEmptyCenterIsSafe() {
        center.dismiss()

        XCTAssertNil(center.current)
    }

    // MARK: Model

    func testAccessibilityAnnouncementCombinesTitleAndMessage() {
        let message = ToastMessage(title: "Thank you", message: "It helps a lot")

        XCTAssertEqual(message.accessibilityAnnouncement, "Thank you. It helps a lot")
    }

    func testAccessibilityAnnouncementUsesTitleAloneWhenMessageIsNil() {
        let message = ToastMessage(title: "Article saved")

        XCTAssertEqual(message.accessibilityAnnouncement, "Article saved")
    }

    func testMessagesWithDistinctIdentifiersAreNotEqual() {
        let first = ToastMessage(title: "Thank you")
        let second = ToastMessage(title: "Thank you")

        XCTAssertNotEqual(first, second)
    }

    func testDefaultDurationIsUsedWhenUnspecified() {
        let message = ToastMessage(title: "Thank you")

        XCTAssertEqual(message.duration, ToastMessage.defaultDuration)
    }

    // MARK: Helpers

    private func makeMessage(
        title: String,
        style: ToastMessage.Style = .info,
        duration: Duration = .seconds(30)
    ) -> ToastMessage {
        ToastMessage(title: title, style: style, duration: duration)
    }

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