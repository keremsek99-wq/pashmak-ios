import Foundation
import XCTest
@testable import PashmakKit

final class ReadingProgressTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func graduate() -> LearnerProgress {
        var progress = LearnerProgress()
        for unit in Curriculum.units {
            for session in Curriculum.sessions(for: unit.id) { progress.complete(session, now: start) }
        }
        return progress
    }

    func testOldSaveOpensAtFirstReadingOnlyAfterAllActualLessons() throws {
        let graduateIDs = graduate().completedSessions
        XCTAssertEqual(graduateIDs.count, 24)
        let oldData = try JSONEncoder().encode(["completedSessions": graduateIDs])
        let p = try JSONDecoder().decode(LearnerProgress.self, from: oldData)
        XCTAssertTrue(p.finishedReadings.isEmpty)
        let first = try XCTUnwrap(p.nextCoreReading)
        XCTAssertEqual(first.id, "p01s1")
        XCTAssertNil(p.nextExtraReading)

        var incomplete = p
        incomplete.completedSessions.removeLast()
        XCTAssertEqual(incomplete.learnedLetterCount, 32)
        incomplete.completedSessions.append(graduateIDs[0])
        XCTAssertNil(incomplete.nextCoreReading)
        XCTAssertFalse(incomplete.canRead(first, hasPlus: true))
        XCTAssertFalse(incomplete.finishReading(first, hasPlus: true))
    }

    func testFirstWeekInterleavesMainAndExtraOnlyWhenChosen() throws {
        var p = graduate()
        let later = try XCTUnwrap(ReadingCatalog.passage("p01s7"))
        let last = try XCTUnwrap(ReadingCatalog.passage("p16s3"))
        XCTAssertFalse(p.finishReading(last, hasPlus: true))
        for session in [1, 4, 2, 5, 3, 6, 7] {
            let choice = try XCTUnwrap(session <= 3 ? p.nextCoreReading : p.nextExtraReading)
            XCTAssertEqual(choice.id, "p01s\(session)")
            XCTAssertEqual(p.canRead(later, hasPlus: true), session == 7)
            XCTAssertTrue(p.finishReading(choice, hasPlus: true, now: start))
        }
        XCTAssertEqual(p.nextCoreReading?.id, "p02s1")
        XCTAssertNil(p.nextExtraReading)
    }

    func testCoreOnlyPathCanFinishAndRecoverEveryExtra() throws {
        var p = graduate()
        let reviews = p.reviews
        let lessons = p.completedSessions
        for index in 1...16 {
            for session in 1...3 {
                let choice = try XCTUnwrap(p.nextCoreReading)
                XCTAssertEqual(choice.set, index)
                XCTAssertEqual(choice.session, session)
                XCTAssertTrue(p.finishReading(choice, hasPlus: true, now: start))
                XCTAssertEqual(p.nextExtraReading?.set, index)
            }
        }
        XCTAssertNil(p.nextCoreReading)
        XCTAssertEqual(p.availableExtras.count, 48) // Each set's last check still needs its sixth text.
        XCTAssertTrue(p.availableExtras.contains { $0.id == "p01s4" })
        for _ in 0..<64 {
            let extra = try XCTUnwrap(p.nextExtraReading)
            XCTAssertTrue(p.finishReading(extra, hasPlus: true, now: start))
        }
        XCTAssertNil(p.nextExtraReading)
        XCTAssertEqual(p.finishedReadings.count, 112)
        XCTAssertEqual(Set(p.finishedReadings).count, 112)
        XCTAssertEqual(p.pastReadings, ReadingCatalog.all)
        XCTAssertTrue(p.pastReadings.allSatisfy { p.canRead($0, hasPlus: false) })
        XCTAssertEqual(p.reviews, reviews)
        XCTAssertEqual(p.completedSessions, lessons)
        XCTAssertEqual(p.sessionDates.count, 24 + 112)
    }

    func testLapseRestoreAndRepeatedCompletionDoNotDuplicateCredit() throws {
        var p = graduate()
        let first = try XCTUnwrap(p.nextCoreReading)
        XCTAssertTrue(p.canRead(first, hasPlus: true))
        let before = p
        XCTAssertFalse(p.finishReading(first, hasPlus: false))
        XCTAssertEqual(p, before)
        XCTAssertTrue(p.finishReading(first, hasPlus: true, now: start))
        let extra = try XCTUnwrap(p.nextExtraReading)
        let next = try XCTUnwrap(p.nextCoreReading)
        let after = p
        XCTAssertFalse(p.finishReading(first, hasPlus: true))
        XCTAssertTrue(p.canRead(first, hasPlus: false))
        XCTAssertFalse(p.finishReading(first, hasPlus: false))
        XCTAssertFalse(p.canRead(next, hasPlus: false))
        XCTAssertFalse(p.canRead(extra, hasPlus: false))
        XCTAssertFalse(p.finishReading(extra, hasPlus: false))
        XCTAssertEqual(p, after)
        XCTAssertTrue(p.finishReading(extra, hasPlus: true, now: start))
        XCTAssertTrue(p.canRead(extra, hasPlus: false))
        XCTAssertEqual(p.nextCoreReading, next)
    }

    func testLongPauseRelaunchAndChangedGoalKeepBothPaths() throws {
        var p = graduate()
        let first = try XCTUnwrap(p.nextCoreReading)
        XCTAssertTrue(p.finishReading(first, hasPlus: true, now: start))
        let data = try JSONEncoder().encode(p)
        var resumed = try JSONDecoder().decode(LearnerProgress.self, from: data)
        XCTAssertEqual(resumed, p)
        resumed.reason = .poetry
        XCTAssertEqual(resumed.nextCoreReading?.id, "p01s2")
        XCTAssertEqual(resumed.nextExtraReading?.id, "p01s4")
        let now = start.addingTimeInterval(180 * 86_400)
        let next = try XCTUnwrap(resumed.nextCoreReading)
        XCTAssertTrue(resumed.finishReading(next, hasPlus: true, now: now))
        XCTAssertEqual(resumed.sessionsThisWeek(now: now), 1)
        XCTAssertEqual(resumed.nextExtraReading?.id, "p01s4")
        XCTAssertEqual(resumed.reviews, p.reviews)
    }

    func testDateCapAndUnknownHistoricalIDsLeaveCourseIntact() throws {
        var p = graduate()
        p.finishedReadings = ["retired", "p01s1", "p01s1"]
        XCTAssertEqual(p.pastReadings.map(\.id), ["p01s1"])
        let next = try XCTUnwrap(p.nextCoreReading)
        XCTAssertEqual(next.id, "p01s2")
        p.sessionDates = Array(repeating: start, count: 205)
        let now = start.addingTimeInterval(86_400)
        XCTAssertTrue(p.finishReading(next, hasPlus: true, now: now))
        XCTAssertEqual(p.sessionDates.count, 200)
        XCTAssertEqual(p.sessionDates.last, now)
        XCTAssertEqual(p.learnedLetterCount, 32)
        XCTAssertEqual(p.reviews.count, 124)
    }
}
