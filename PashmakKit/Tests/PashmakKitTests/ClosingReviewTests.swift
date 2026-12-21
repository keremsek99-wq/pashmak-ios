import Foundation
import XCTest
@testable import PashmakKit

final class ClosingReviewTests: XCTestCase {
    private let today = Date(timeIntervalSince1970: 1_800_000_000)

    private func learner(after count: Int = 2, due: Bool = true) throws -> LearnerProgress {
        var p = LearnerProgress()
        p.reason = .family
        for _ in 0..<count {
            let plan = try XCTUnwrap(p.nextSession())
            p.complete(plan, now: due ? today.addingTimeInterval(-3 * 86_400) : today)
        }
        return p
    }

    private func restart(_ p: LearnerProgress) throws -> LearnerProgress {
        try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
    }

    private func markedAnswers(_ run: LessonRun) -> [(index: Int, key: String)] {
        run.steps.enumerated().compactMap { index, step in
            guard case .read(let word, nil) = step, run.isClosingReview(word) else { return nil }
            return (index, "w:" + word.text)
        }
    }

    func testSameBudgetAndOnlyIndependentDueWordsAcrossAllGoals() throws {
        for goal in Reason.allCases {
            var p = LearnerProgress()
            p.reason = goal
            var count = 0
            for day in 0..<24 {
                let now = today.addingTimeInterval(Double(day) * 86_400)
                let plan = try XCTUnwrap(p.nextSession())
                let before = p.reviews
                let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: true, now: now))
                let warm = Set(try XCTUnwrap(p.lessonDraft).warmUpIDs)
                let built = Set(p.buildWords(for: plan).map { "w:" + $0.text })
                XCTAssertLessThanOrEqual(warm.count, 4)
                let keys = run.steps.compactMap { step -> String? in
                    if case .read(let word, nil) = step { return "w:" + word.text }
                    return nil
                }
                count += keys.count
                XCTAssertEqual(keys.count, p.lessonWords(for: plan, reviewIDs: warm).count)
                XCTAssertEqual(keys.count, Set(keys).count)
                if plan.closingLine != nil {
                    XCTAssertEqual(keys.count, 7)
                    let unseen = plan.words.map { "w:" + $0.text }.filter { before[$0] == nil }
                    XCTAssertEqual(Array(keys.prefix(unseen.count)), unseen)
                }
                let graded = markedAnswers(run).map { $0.key }
                XCTAssertTrue(Set(graded).isDisjoint(with: warm.union(built)))
                for id in graded {
                    XCTAssertNotNil(plan.closingLine)
                    XCTAssertTrue(plan.words.contains { "w:" + $0.text == id })
                    XCTAssertLessThanOrEqual(try XCTUnwrap(before[id]).due, now)
                }
                XCTAssertEqual(before, p.reviews)
                for i in run.steps.indices {
                    XCTAssertTrue(p.answerLesson(run, at: i, success: true, hasPlus: true, now: now))
                }
                for id in graded {
                    let item = try XCTUnwrap(before[id])
                    XCTAssertEqual(p.reviews[id], ReviewSchedule.review(item, success: true, now: now))
                }
            }
            XCTAssertEqual(count, 131)
            XCTAssertEqual(p.reviews.count, 124)
            XCTAssertEqual(p.sessionDates.count, 24)
        }
    }

    func testExplicitAnswerSurvivesExitAndCannotBeCountedTwice() throws {
        for success in [true, false] {
            var p = try learner()
            let plan = try XCTUnwrap(p.nextSession())
            let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
            let target = try XCTUnwrap(markedAnswers(run).first)
            let item = try XCTUnwrap(p.reviews[target.key])
            let expected = ReviewSchedule.review(item, success: success, now: today)
            for i in 0...target.index {
                XCTAssertTrue(p.answerLesson(run, at: i, success: i != target.index || success, hasPlus: false, now: today))
            }
            XCTAssertFalse(p.answerLesson(run, at: target.index, success: !success, hasPlus: false, now: today))
            XCTAssertEqual(p.reviews[target.key], expected)
            XCTAssertEqual(p.sessionDates.count, 2)
            p.reason = .poetry
            p = try restart(p)
            let later = today.addingTimeInterval(8 * 86_400)
            let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: later))
            XCTAssertEqual(resumed.startIndex, target.index + 1)
            XCTAssertEqual(resumed.steps, run.steps)
            for i in resumed.startIndex..<resumed.steps.count {
                XCTAssertTrue(p.answerLesson(resumed, at: i, success: true, hasPlus: false, now: later))
            }
            XCTAssertEqual(p.reviews[target.key], expected)
            XCTAssertEqual(p.practiceIDs.contains(target.key), !success)
            XCTAssertEqual(p.sessionDates.count, 3)
        }
    }

    func testOutsideReviewWinsEvenAfterItsNewDateHasPassed() throws {
        var p = try learner()
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        let target = try XCTUnwrap(markedAnswers(run).first)
        p.record(reviewOf: target.key, success: true, now: today)
        let updated = try XCTUnwrap(p.reviews[target.key])
        let later = updated.due.addingTimeInterval(86_400)
        p = try restart(p)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: later))
        XCTAssertEqual(resumed.steps, run.steps)
        for i in resumed.startIndex..<resumed.steps.count {
            XCTAssertTrue(p.answerLesson(resumed, at: i, success: i != target.index, hasPlus: false, now: later))
        }
        XCTAssertEqual(p.reviews[target.key], updated)
        XCTAssertFalse(p.practiceIDs.contains(target.key))
    }

    func testWarmUpCannotBeUndoneByRepeatedPractice() throws {
        var p = try learner(due: false)
        let key = "w:بابا"
        p.reviews[key]?.due = today
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertEqual(p.lessonDraft?.warmUpIDs, [key])
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        let actual = try XCTUnwrap(p.reviews[key])
        var repeated = false
        for i in run.steps.indices.dropFirst() {
            var success = true
            if case .read(let word, nil) = run.steps[i], "w:" + word.text == key {
                XCTAssertFalse(run.isClosingReview(word))
                repeated = true
                success = false
            }
            XCTAssertTrue(p.answerLesson(run, at: i, success: success, hasPlus: false, now: today))
        }
        XCTAssertTrue(repeated)
        XCTAssertEqual(p.reviews[key], actual)
        XCTAssertFalse(p.practiceIDs.contains(key))
    }

    func testV5DraftKeepsOriginalOrderWhenCardsBecomeDue() throws {
        var p = try learner(due: false)
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        let data = try JSONEncoder().encode(p)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("closingDue"))
        p = try JSONDecoder().decode(LearnerProgress.self, from: data)
        let later = today.addingTimeInterval(5 * 86_400)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: later))
        XCTAssertEqual(resumed.startIndex, 1)
        XCTAssertEqual(resumed.steps, run.steps)
        XCTAssertTrue(markedAnswers(resumed).isEmpty)
    }

    func testInvalidSnapshotCannotDropANewWordOrGradeABuild() throws {
        var p = try learner(due: false)
        let plan = try XCTUnwrap(p.nextSession())
        let unseen = try XCTUnwrap(plan.words.first { p.reviews["w:" + $0.text] == nil })
        let built = try XCTUnwrap(p.buildWords(for: plan).first)
        let key = "w:" + unseen.text
        let existing = "w:" + built.text
        let original = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        p.lessonDraft?.closingDue = [key: today, existing: today, "w:unknown": today]
        p = try restart(p)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertEqual(resumed.steps, original.steps)
        XCTAssertTrue(markedAnswers(resumed).isEmpty)
        for i in resumed.steps.indices {
            XCTAssertTrue(p.answerLesson(resumed, at: i, success: true, hasPlus: false, now: today))
        }
        XCTAssertNotNil(p.reviews[key])
        XCTAssertEqual(p.reviews[existing]?.stage, 0)
    }

    func testFourSetGraduateKeepsArchiveAndContinuesWithFamily() throws {
        var p = try learner(after: 24)
        let old = Array(ReadingCatalog.all.prefix(28))
        p.finishedReadings = old.map(\.id)
        p = try restart(p)
        XCTAssertEqual(ReadingCatalog.setCount, 16)
        XCTAssertEqual(p.pastReadings, old)
        XCTAssertTrue(old.allSatisfy { p.canRead($0, hasPlus: false) })
        let first = try XCTUnwrap(p.nextCoreReading)
        XCTAssertEqual(first.id, "p05s1")
        XCTAssertNil(p.beginReading(first, hasPlus: false, now: today))
        XCTAssertTrue(p.finishReading(first, hasPlus: true, now: today))
        XCTAssertEqual(p.nextCoreReading?.id, "p05s2")
        XCTAssertEqual(p.nextExtraReading?.id, "p05s4")
        XCTAssertEqual(p.pastReadings.count, 29)
    }
}
