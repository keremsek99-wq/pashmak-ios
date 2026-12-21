import Foundation
import XCTest
@testable import PashmakKit

final class LessonRunTests: XCTestCase {
    private let today = Date(timeIntervalSince1970: 1_800_000_000)

    private func learner(after count: Int, due: Bool = false) throws -> LearnerProgress {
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

    func testAllGoalsRestartAfterEveryStepWithoutRepeatingOrSkipping() throws {
        for goal in Reason.allCases {
            var p = LearnerProgress()
            p.reason = goal
            for day in 0..<24 {
                let now = today.addingTimeInterval(Double(day) * 86_400)
                let plan = try XCTUnwrap(p.nextSession())
                let initial = try XCTUnwrap(p.beginLesson(plan, hasPlus: true, now: now))
                XCTAssertFalse(initial.steps.isEmpty)
                XCTAssertEqual(initial.startIndex, 0)
                for i in initial.steps.indices {
                    p = try restart(p)
                    let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: true, now: now))
                    XCTAssertEqual(run.steps, initial.steps)
                    XCTAssertEqual(run.startIndex, i)
                    XCTAssertEqual(p.completedSessions.count, day)
                    XCTAssertEqual(p.sessionDates.count, day)
                    XCTAssertFalse(p.answerLesson(run, at: i + 1, success: true, hasPlus: true, now: now))
                    XCTAssertTrue(p.answerLesson(run, at: i, success: i % 3 != 0, hasPlus: true, now: now))
                    XCTAssertFalse(p.answerLesson(run, at: i, success: true, hasPlus: true, now: now))
                }
                XCTAssertNil(p.lessonDraft)
                XCTAssertEqual(p.sessionDates.count, day + 1)
            }
            XCTAssertEqual(p.learnedLetterCount, 32)
            XCTAssertEqual(p.reviews.count, 124)
            XCTAssertEqual(p.nextCoreReading?.id, "p01s1")
        }
    }

    func testNotYetSurvivesRestartAndDoesNotGiveEarlyCredit() throws {
        var p = try learner(after: 0)
        let first = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(first, hasPlus: false, now: today))
        let target = try XCTUnwrap(run.steps.firstIndex { if case .read(_, nil) = $0 { return true }; return false })
        guard case .read(let word, _) = run.steps[target] else { return XCTFail("Expected a reading") }
        for i in 0...target {
            XCTAssertTrue(p.answerLesson(run, at: i, success: i != target, hasPlus: false, now: today))
        }
        XCTAssertTrue(p.reviews.isEmpty)
        XCTAssertTrue(p.learnedLetters.isEmpty)
        XCTAssertTrue(p.sessionDates.isEmpty)
        p = try restart(p)
        let resumed = try XCTUnwrap(p.beginLesson(first, hasPlus: false, now: today))
        XCTAssertEqual(resumed.startIndex, target + 1)
        for i in resumed.startIndex..<resumed.steps.count {
            XCTAssertTrue(p.answerLesson(resumed, at: i, success: true, hasPlus: false, now: today))
        }
        XCTAssertEqual(p.dueReviews(now: today).map(\.id), ["w:" + word.text])
        XCTAssertEqual(p.sessionDates, [today])
    }

    func testRestoreOnlyUnansweredWarmUpsEvenAfterSeparateReviewAndAWeekAway() throws {
        var p = try learner(after: 5, due: true)
        let plan = try XCTUnwrap(p.nextSession())
        var bread = try XCTUnwrap(p.reviews["w:نان"])
        bread.due = .distantPast
        p.reviews[bread.id] = bread
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        let warm = try XCTUnwrap(p.lessonDraft?.warmUpIDs)
        XCTAssertEqual(warm.count, 4)
        XCTAssertEqual(warm.first, bread.id)
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        p.record(reviewOf: warm[2], success: false, now: today)
        p = try restart(p)
        let later = today.addingTimeInterval(8 * 86_400)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: later))
        XCTAssertEqual(resumed.startIndex, 2)
        XCTAssertEqual(p.lessonDraft?.pendingWarmUpIDs, [warm[1], warm[3]])
        XCTAssertEqual(resumed.steps[2], run.steps[1])
        XCTAssertEqual(resumed.steps[3], run.steps[3])
        XCTAssertEqual(resumed.steps.dropFirst(4), run.steps.dropFirst(4))
        XCTAssertFalse(resumed.steps.dropFirst(2).contains {
            if case .read(let word, _) = $0 { return word.text == "نان" }
            return false
        })
        for i in resumed.startIndex..<resumed.steps.count {
            XCTAssertTrue(p.answerLesson(resumed, at: i, success: true, hasPlus: false, now: later))
        }
        XCTAssertEqual(p.reviews[bread.id]?.stage, bread.stage + 1)
    }

    func testNewerCourtyardReviewWinsOverEarlierReadingMiss() throws {
        var p = try learner(after: 2)
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        var wordID: String?
        for i in run.steps.indices.dropLast() {
            let id: String?
            if case .read(let word, nil) = run.steps[i], p.reviews["w:" + word.text] != nil {
                id = "w:" + word.text
            } else {
                id = nil
            }
            XCTAssertTrue(p.answerLesson(run, at: i, success: id == nil, hasPlus: false, now: today))
            if let id { wordID = id }
        }
        let id = try XCTUnwrap(wordID)
        let later = today.addingTimeInterval(3 * 86_400)
        p.record(reviewOf: id, success: true, now: later)
        let reviewed = try XCTUnwrap(p.reviews[id])
        XCTAssertGreaterThan(reviewed.due, later)
        p = try restart(p)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: later))
        XCTAssertEqual(resumed.startIndex, run.steps.count - 1)
        XCTAssertTrue(p.answerLesson(resumed, at: resumed.startIndex, success: true, hasPlus: false, now: later))
        XCTAssertEqual(p.reviews[id], reviewed)
    }

    func testGoalChangeDoesNotShuffleTheOpenLesson() throws {
        var p = try learner(after: 1)
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        p.reason = .partner
        p = try restart(p)
        let changed = try XCTUnwrap(p.nextSession())
        XCTAssertNotEqual(plan.words, changed.words)
        let restored = try XCTUnwrap(p.beginLesson(changed, hasPlus: false, now: today))
        XCTAssertEqual(restored.steps, run.steps)
        XCTAssertEqual(restored.startIndex, 1)
        for i in restored.startIndex..<restored.steps.count {
            XCTAssertTrue(p.answerLesson(restored, at: i, success: true, hasPlus: false, now: today))
        }
        XCTAssertEqual(p.nextSession(), Curriculum.sessions(for: 1, reason: .partner)[2])
    }

    func testExpiryAtLastStepKeepsDraftAndBlocksBothResumeAndCompletion() throws {
        var p = try learner(after: 6)
        let plan = try XCTUnwrap(p.nextSession())
        XCTAssertNil(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertNil(p.lessonDraft)
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: true, now: today))
        let last = run.steps.count - 1
        XCTAssertEqual(run.steps.last, .line(CoursePrompts.preview))
        for i in 0..<last {
            XCTAssertTrue(p.answerLesson(run, at: i, success: true, hasPlus: true, now: today))
        }
        let before = p
        XCTAssertFalse(p.answerLesson(run, at: last, success: true, hasPlus: false, now: today))
        XCTAssertNil(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertEqual(p, before)
        p = try restart(p)
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: true, now: today))
        XCTAssertEqual(resumed.startIndex, last)
        XCTAssertTrue(p.answerLesson(resumed, at: last, success: true, hasPlus: true, now: today))
        XCTAssertNil(p.beginLesson(plan, hasPlus: true, now: today))
        XCTAssertNil(p.lessonDraft)
        XCTAssertEqual(p.completedSessions.count, 7)
    }

    func testMalformedDraftDoesNotDestroyPreviousWork() throws {
        var p = try learner(after: 3)
        let next = try XCTUnwrap(p.nextSession())
        _ = try XCTUnwrap(p.beginLesson(next, hasPlus: false, now: today))
        let data = try JSONEncoder().encode(p)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        var draft = try XCTUnwrap(json["lessonDraft"] as? [String: Any])
        draft["completed"] = -1
        for entry in [draft as Any, "bad" as Any, NSNull() as Any] {
            json["lessonDraft"] = entry
            var restored = try JSONDecoder().decode(LearnerProgress.self, from: JSONSerialization.data(withJSONObject: json))
            let run = try XCTUnwrap(restored.beginLesson(next, hasPlus: false, now: today))
            XCTAssertEqual(run.startIndex, 0)
            XCTAssertEqual(restored.completedSessions, p.completedSessions)
            XCTAssertEqual(restored.reviews, p.reviews)
        }
    }

    func testMultipleMessageDraftsAndLegacyMigration() throws {
        var p = try learner(after: 24, due: true)
        let first = try XCTUnwrap(p.nextCoreReading)
        XCTAssertTrue(p.finishReading(first, hasPlus: true, now: today))
        let main = try XCTUnwrap(p.nextCoreReading)
        let extra = try XCTUnwrap(p.nextExtraReading)
        let warm = try XCTUnwrap(p.beginReading(extra, hasPlus: true, now: today))
        XCTAssertEqual(warm.count, 4)
        p.record(reviewOf: warm[0].id, success: true, now: today)
        var old = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(p)) as? [String: Any])
        old.removeValue(forKey: "readingDrafts")
        old["readingDraft"] = ["id": extra.id, "warmUpIDs": Array(warm.dropFirst()).map(\.id)] as [String: Any]
        p = try JSONDecoder().decode(LearnerProgress.self, from: JSONSerialization.data(withJSONObject: old))
        XCTAssertTrue(p.isReadingInProgress(extra))
        _ = try XCTUnwrap(p.beginReading(main, hasPlus: true, now: today))
        p.record(reviewOf: warm[2].id, success: true, now: today)
        p = try restart(p)
        XCTAssertTrue(p.isReadingInProgress(main))
        XCTAssertTrue(p.isReadingInProgress(extra))
        let later = today.addingTimeInterval(9 * 86_400)
        let remaining = try XCTUnwrap(p.beginReading(extra, hasPlus: true, now: later))
        XCTAssertEqual(remaining.map(\.id), [warm[1].id, warm[3].id])
        XCTAssertTrue(p.finishReading(extra, hasPlus: true, now: later))
        XCTAssertTrue(p.isReadingInProgress(main))
        XCTAssertFalse(p.isReadingInProgress(extra))
        XCTAssertNil(p.beginReading(main, hasPlus: false, now: later))
        XCTAssertTrue(p.finishReading(main, hasPlus: true, now: later))
        XCTAssertTrue(p.readingDrafts.isEmpty)
    }
}
