import XCTest
@testable import PashmakKit

final class TrialWeekTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func at(_ text: String) -> Date { ISO8601DateFormatter().date(from: text)! }

    func testReminderIsFiveDaysAfterTheStartUntilItHasPassed() {
        let start = at("2027-01-10T15:00:00Z")
        XCTAssertEqual(TrialWeek.reminderDate(start: start, now: start), at("2027-01-15T15:00:00Z"))
        XCTAssertNil(TrialWeek.reminderDate(start: start, now: at("2027-01-15T14:59:30Z")))
        XCTAssertNil(TrialWeek.reminderDate(start: start, now: at("2027-01-16T09:00:00Z")))
    }

    func testNudgeIsTheEveningAfterTheLastSession() {
        let start = at("2027-01-10T15:00:00Z")
        // Bought the free week, no session since: day 1 at 19:00.
        XCTAssertEqual(TrialWeek.nudgeDate(start: start, lastActivity: start, now: start, calendar: calendar),
                       at("2027-01-11T19:00:00Z"))
        // A session late on day 2 moves it to day 3.
        let late = at("2027-01-12T21:30:00Z")
        XCTAssertEqual(TrialWeek.nudgeDate(start: start, lastActivity: late, now: late, calendar: calendar),
                       at("2027-01-13T19:00:00Z"))
        // A session that predates the purchase counts from the purchase.
        XCTAssertEqual(TrialWeek.nudgeDate(start: start, lastActivity: at("2027-01-09T08:00:00Z"), now: start, calendar: calendar),
                       at("2027-01-11T19:00:00Z"))
    }

    func testNoNudgeAfterDayThreeOrTooSoon() {
        let start = at("2027-01-10T15:00:00Z")
        let dayThree = at("2027-01-13T10:00:00Z")
        XCTAssertNil(TrialWeek.nudgeDate(start: start, lastActivity: dayThree, now: dayThree, calendar: calendar))
        // Less than an hour before the slot: skip rather than buzz right away.
        XCTAssertNil(TrialWeek.nudgeDate(start: start, lastActivity: start, now: at("2027-01-11T18:30:00Z"), calendar: calendar))
    }

    func testNoNudgeOnADayTheReglazeReminderAlreadyHas() {
        let start = at("2027-01-10T15:00:00Z")
        XCTAssertNil(TrialWeek.nudgeDate(start: start, lastActivity: start, now: start, calendar: calendar,
                                         avoiding: at("2027-01-11T19:00:00Z")))
        XCTAssertEqual(TrialWeek.nudgeDate(start: start, lastActivity: start, now: start, calendar: calendar,
                                           avoiding: at("2027-01-12T19:00:00Z")),
                       at("2027-01-11T19:00:00Z"))
    }

    func testReminderOfferShowsOnceWhileNotificationsAreUndecided() {
        XCTAssertTrue(ReminderOffer.shouldOffer(alreadyOffered: false, remindersOn: false, permissionUndecided: true, unitDone: false))
        XCTAssertFalse(ReminderOffer.shouldOffer(alreadyOffered: true, remindersOn: false, permissionUndecided: true, unitDone: false))
        XCTAssertFalse(ReminderOffer.shouldOffer(alreadyOffered: false, remindersOn: true, permissionUndecided: true, unitDone: false))
        XCTAssertFalse(ReminderOffer.shouldOffer(alreadyOffered: false, remindersOn: false, permissionUndecided: false, unitDone: false))
        XCTAssertFalse(ReminderOffer.shouldOffer(alreadyOffered: false, remindersOn: false, permissionUndecided: true, unitDone: true))
    }

    func testFreeWeekDayIsElapsedDaysCappedAtSix() {
        let start = at("2027-01-10T15:00:00Z")
        XCTAssertEqual(TrialRenewal.day(start: start, now: start), 0)
        XCTAssertEqual(TrialRenewal.day(start: start, now: at("2027-01-11T14:59:00Z")), 0)
        XCTAssertEqual(TrialRenewal.day(start: start, now: at("2027-01-11T15:00:00Z")), 1)
        XCTAssertEqual(TrialRenewal.day(start: start, now: at("2027-01-30T09:00:00Z")), 6)
        XCTAssertEqual(TrialRenewal.day(start: start, now: at("2027-01-09T09:00:00Z")), 0)
    }

    func testTheRenewalQuestionIsAskedOnceAndOnlyWhenRenewalIsOff() {
        XCTAssertTrue(TrialRenewal.shouldAsk(willRenew: false, alreadyAsked: false))
        XCTAssertFalse(TrialRenewal.shouldAsk(willRenew: false, alreadyAsked: true))
        XCTAssertFalse(TrialRenewal.shouldAsk(willRenew: true, alreadyAsked: false))
        XCTAssertEqual(TrialRenewal.reasons, ["price", "time", "fit", "trying", "later"])
    }
}
