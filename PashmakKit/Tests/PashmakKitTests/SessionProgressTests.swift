import Foundation
import XCTest
@testable import PashmakKit

final class SessionProgressTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testOfferAndGoalExamplesFollowTheActualCourse() throws {
        XCTAssertEqual(Access.freeSessionCount, 6)
        for reason in Reason.allCases {
            var progress = LearnerProgress()
            progress.reason = reason
            var first: Int?
            var freeLessons = 0
            for _ in 0..<24 {
                let lesson = try XCTUnwrap(progress.nextSession())
                if Access.isOpen(lesson, hasPlus: false) { freeLessons += 1 }
                if first == nil && progress.readingWords(for: lesson).contains(where: { $0.tags.contains(reason) }) {
                    first = lesson.unit
                }
                progress.complete(lesson, now: start)
                XCTAssertTrue(progress.isDone(lesson))
            }
            XCTAssertEqual(freeLessons, Access.freeSessionCount)
            XCTAssertEqual(reason.firstExampleUnit, try XCTUnwrap(first))
        }
    }

    func testCompletedCourseRetainsAllCardsAndShowsSixAtATime() throws {
        var progress = LearnerProgress()
        for unit in Curriculum.units {
            for session in Curriculum.sessions(for: unit.id) { progress.complete(session, now: start) }
        }
        let decoded = try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertNil(decoded.nextSession())
        XCTAssertEqual(decoded.learnedLetterCount, 32)
        XCTAssertEqual(decoded.reviews.count, 124)
        XCTAssertEqual(decoded.dueReviews(now: start.addingTimeInterval(2 * 86_400)).count, 6)
        XCTAssertEqual(decoded.dueReviews(now: start.addingTimeInterval(2 * 86_400), limit: .max).count, 124)
    }

    func testEveryRouteReadsEveryWordBeforeSchedulingIt() {
        for reason in Reason.allCases {
            var progress = LearnerProgress()
            progress.reason = reason
            var read = Set<String>()
            for unit in Curriculum.units {
                for session in Curriculum.sessions(for: unit.id, reason: reason) {
                    let words = progress.readingWords(for: session)
                    XCTAssertEqual(words.count, min(session.words.count, session.index == 2 ? 7 : 5))
                    let texts = words.map(\.text)
                    XCTAssertEqual(Set(texts).count, words.count)
                    let known = Set(progress.learnedLetters + session.newLetters)
                    XCTAssertTrue(texts.allSatisfy { Script.isReadable($0, with: known) })
                    read.formUnion(texts)
                    let answers = Dictionary(uniqueKeysWithValues: texts.map { ($0, true) })
                    progress.complete(session, readings: answers, now: start)
                    let scheduled = progress.reviews.values.filter { $0.kind == .word }.map(\.id)
                    XCTAssertEqual(Set(scheduled), Set(read.map { "w:" + $0 }), session.id)
                }
                XCTAssertTrue(Set(unit.words.map(\.text)).isSubset(of: read), "\(reason), unit \(unit.id)")
                if unit.id == Access.freeUnits { XCTAssertEqual(read.count, 20) }
            }
            XCTAssertEqual(read.count, 91)
            XCTAssertEqual(progress.completedSessions.count, 24)
        }
    }

    func testClosingSessionUsesActualHistoryAfterGoalChange() {
        for unit in Curriculum.units {
            var progress = LearnerProgress()
            progress.complete(Curriculum.sessions(for: unit.id, reason: .family)[0], now: start)
            progress.complete(Curriculum.sessions(for: unit.id, reason: .travel)[1], now: start)
            let closing = Curriculum.sessions(for: unit.id, reason: .poetry)[2]
            let missing = closing.words.filter { progress.reviews["w:\($0.text)"] == nil }
            XCTAssertEqual(Array(progress.readingWords(for: closing).prefix(missing.count)), missing)
            progress.complete(closing, now: start)
            XCTAssertTrue(unit.words.allSatisfy { progress.reviews["w:\($0.text)"] != nil })
        }
    }

    func testNotYetIsDueAtNextReviewAndUnansweredWordsAreExcluded() throws {
        let session = Curriculum.sessions(for: 1)[1]
        var progress = LearnerProgress()
        progress.complete(session, readings: ["مامان": false, "نان": true], now: start)
        XCTAssertEqual(progress.dueReviews(now: start).map(\.id), ["w:مامان"])
        let bread = try XCTUnwrap(progress.reviews["w:نان"])
        XCTAssertEqual(bread.due, Calendar.current.date(byAdding: .day, value: 1, to: start))
        XCTAssertNil(progress.reviews["w:بام"])
        progress.complete(session, readings: ["بام": true], now: start)
        XCTAssertNil(progress.reviews["w:بام"])
        XCTAssertEqual(progress.sessionDates, [start])
    }

    func testLeavingAfterFiveAnswersPreservesOnlyThoseFiveAcrossRelaunch() throws {
        var progress = LearnerProgress()
        for plan in Curriculum.sessions(for: 1).prefix(2) { progress.complete(plan, now: start) }
        let now = start.addingTimeInterval(2 * 86_400)
        let due = progress.dueReviews(now: now, limit: .max)
        XCTAssertGreaterThanOrEqual(due.count, 6)
        let answered = due.prefix(5)
        for item in answered {
            progress.record(reviewOf: item.id, success: true, now: now)
            progress.record(reviewOf: item.id, success: true, now: now)
        }
        let data = try JSONEncoder().encode(progress)
        let after = try JSONDecoder().decode(LearnerProgress.self, from: data)
        XCTAssertTrue(answered.allSatisfy { after.reviews[$0.id]?.stage == 1 })
        let remaining = after.dueReviews(now: now, limit: .max)
        XCTAssertEqual(Set(remaining.map(\.id)), Set(due.dropFirst(5).map(\.id)))
        XCTAssertEqual(after.completedSessions.count, 2)
        XCTAssertEqual(after.sessionDates.count, 2)
    }
}
