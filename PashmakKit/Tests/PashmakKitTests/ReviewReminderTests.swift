import Foundation
import XCTest
@testable import PashmakKit

final class ReviewReminderTests: XCTestCase {
    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(secondsFromGMT: 0)!
        return value
    }

    private func date(_ day: Int, _ hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    func testFirstDueAfterEveningWaitsUntilNextEvening() {
        let fire = ReviewSchedule.reminderDate(due: date(23, 22), now: date(22, 22), calendar: calendar)
        XCTAssertEqual(fire, date(24, 19))
    }

    func testDueAtEveningUsesThatEvening() {
        let fire = ReviewSchedule.reminderDate(due: date(23, 19), now: date(22, 19), calendar: calendar)
        XCTAssertEqual(fire, date(23, 19))
    }

    func testOverdueCardsStillRespectOneHourBuffer() {
        for (hour, expectedDay) in [(17, 22), (18, 23), (22, 23)] {
            let fire = ReviewSchedule.reminderDate(due: date(21, 22), now: date(22, hour), calendar: calendar)
            XCTAssertEqual(fire, date(expectedDay, 19))
        }
    }
}
