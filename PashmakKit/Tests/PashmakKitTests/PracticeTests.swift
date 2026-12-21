import Foundation
import XCTest
@testable import PashmakKit

final class PracticeTests: XCTestCase {
    private let today = Date(timeIntervalSince1970: 1_800_000_000)
    private var later: Date { today.addingTimeInterval(3 * 86_400) }

    private func learner(_ count: Int) throws -> LearnerProgress {
        var p = LearnerProgress()
        for _ in 0..<count {
            let plan = try XCTUnwrap(p.nextSession())
            p.complete(plan, now: today)
        }
        return p
    }

    private func word(_ text: String) throws -> Word {
        try XCTUnwrap(Curriculum.units.flatMap(\.words).first { $0.text == text })
    }

    func testRoundKeepsOldestAndPrioritizesOnlyTwoDueMisses() {
        var cards: [ReviewItem] = []
        for i in 0...7 {
            let date = today.addingTimeInterval(Double(i - 6))
            cards.append(ReviewItem(id: "w:\(i)", kind: .word, due: date, lastReviewed: date))
        }
        func ids(_ limit: Int) -> [String] {
            ReviewSchedule.dueItems(Array(cards.reversed()), now: today, limit: limit,
                                    prioritizing: ["w:4", "w:5", "w:6", "w:7"]).map(\.id)
        }
        XCTAssertEqual(ids(-1), [])
        XCTAssertEqual(ids(0), [])
        XCTAssertEqual(ids(1), ["w:0"])
        XCTAssertEqual(ids(2), ["w:0","w:4"])
        XCTAssertEqual(ids(4), ["w:0","w:4","w:5","w:1"])
        XCTAssertEqual(ids(6), ["w:0","w:4","w:5","w:1","w:2","w:3"])
        XCTAssertEqual(ids(.max), ["w:0","w:4","w:5","w:1","w:2","w:3","w:6"])
    }

    func testTieBreakAndExpiredCardStayStableAcrossRelaunch() throws {
        var p = try learner(24)
        let all = p.dueReviews(now: later, limit: .max)
        XCTAssertEqual(all.count, 124)
        XCTAssertEqual(all.map(\.id), all.map(\.id).sorted())
        for item in all.suffix(3) { p.practiceTurns[item.id] = 0 }
        let restored = try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(restored.dueReviews(now: later), p.dueReviews(now: later))
        XCTAssertEqual(restored.dueReviews(now: later).first, all.first)
        XCTAssertEqual(restored.dueReviews(now: later, limit: .max).count, 124)
        XCTAssertEqual(Set(restored.dueReviews(now: later, limit: .max)), Set(all))
    }

    func testExplicitMissPersistsUntilAValidSuccessfulReview() throws {
        var p = try learner(1)
        let next = try XCTUnwrap(p.nextSession())
        let id = "w:مامان"
        p.complete(next, readings: ["مامان": false], now: today)
        XCTAssertEqual(p.practiceIDs, [id])
        p.record(reviewOf: id, success: false, now: today)
        let due = try XCTUnwrap(p.reviews[id]?.due)
        XCTAssertGreaterThan(due, today)
        p.record(reviewOf: id, success: true, now: today)
        XCTAssertTrue(p.practiceIDs.contains(id))
        XCTAssertFalse(p.dueReviews(now: today).contains { $0.id == id })
        p = try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(p.practiceIDs, [id])
        p.record(reviewOf: id, success: true, now: due)
        XCTAssertTrue(p.practiceIDs.isEmpty)
        XCTAssertEqual(p.reviews[id]?.stage, 1)
    }

    func testNewLetterRetryIsNotDueOrCreditedBeforeItShouldBe() throws {
        var p = try learner(0)
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        let idx = try XCTUnwrap(run.steps.firstIndex { if case .pick(_, nil) = $0 { return true }; return false })
        guard case .pick(let letter, _) = run.steps[idx] else { return XCTFail() }
        for i in 0...idx {
            XCTAssertTrue(p.answerLesson(run, at: i, success: i != idx, hasPlus: false, now: today))
        }
        XCTAssertTrue(p.practiceIDs.isEmpty)
        XCTAssertTrue(p.reviews.isEmpty)
        p = try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        for i in resumed.startIndex..<resumed.steps.count {
            XCTAssertTrue(p.answerLesson(resumed, at: i, success: true, hasPlus: false, now: today))
        }
        let id = "l:\(letter)"
        XCTAssertEqual(p.practiceIDs, [id])
        XCTAssertTrue(p.dueReviews(now: today).isEmpty)
        XCTAssertTrue(p.dueReviews(now: later).contains { $0.id == id })
        p.record(reviewOf: id, success: true, now: later)
        XCTAssertTrue(p.practiceIDs.isEmpty)
    }

    func testSixthLessonBreadMissKeepsItsExistingStage() throws {
        var p = try learner(5)
        let next = try XCTUnwrap(p.nextSession())
        let bread = try XCTUnwrap(p.reviews["w:نان"])
        p.complete(next, readings: ["نان": false], now: today)
        XCTAssertTrue(p.practiceIDs.contains(bread.id))
        XCTAssertEqual(p.reviews[bread.id]?.stage, bread.stage)
        XCTAssertEqual(p.reviews[bread.id]?.due, today)
    }

    func testV4AndDamagedOptionalDataRetainDraftAndReviews() throws {
        var p = try learner(4)
        let lesson = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(lesson, hasPlus: false, now: today))
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        let bytes = try JSONEncoder().encode(p)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
        var draft = try XCTUnwrap(json["lessonDraft"] as? [String: Any])
        draft.removeValue(forKey: "retryLetterIDs")
        json["lessonDraft"] = draft
        json.removeValue(forKey: "practiceTurns")
        for variant in 0...2 {
            if variant == 1 { json["practiceTurns"] = "invalid" }
            if variant == 2 { json["practiceTurns"] = ["retired": 0, "w:بابا": -5] }
            let data = try JSONSerialization.data(withJSONObject: json)
            var restored = try JSONDecoder().decode(LearnerProgress.self, from: data)
            XCTAssertEqual(restored, p)
            XCTAssertEqual(restored.beginLesson(lesson, hasPlus: false, now: today)?.startIndex, 1)
        }
    }

    func testInvalidRetryInDraftCannotSkipOrFlagAnUnseenLetter() throws {
        var p = try learner(0)
        let plan = try XCTUnwrap(p.nextSession())
        let run = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertTrue(p.answerLesson(run, at: 0, success: true, hasPlus: false, now: today))
        p.lessonDraft?.retryLetterIDs = ["l:ب", "l:ا", "l:ه"]
        let resumed = try XCTUnwrap(p.beginLesson(plan, hasPlus: false, now: today))
        XCTAssertEqual(resumed.startIndex, 1)
        XCTAssertNil(p.lessonDraft?.retryLetterIDs)
    }

    func testAllExampleWordsAreLearnedAndAllCourseWordsGetAnExample() throws {
        let p = try learner(24)
        var covered = Set<String>()
        let course = Set(Curriculum.units.flatMap(\.words).map(\.text))
        for sample in PracticePhrase.all {
            let words = PracticeContext.words(in: sample.text)
            XCTAssertTrue(words.isSubset(of: course))
            XCTAssertTrue(words.count >= 2)
            XCTAssertFalse(sample.latin.isEmpty || sample.meaning.isEmpty || sample.meaningTR.isEmpty)
            covered.formUnion(words)
        }
        XCTAssertEqual(covered, course)
        for word in course {
            let sample = try XCTUnwrap(PracticeContext.examples(word, learned: p.reviews, letters: Set(p.learnedLetters)).first)
            XCTAssertTrue(PracticeContext.words(in: sample.text).contains(word))
        }
    }

    func testExampleWaitsForACompanionWordAndItsLetters() throws {
        let p = try learner(24)
        let letters = Set(p.learnedLetters)
        var learned = p.reviews
        learned.removeValue(forKey: "w:سیب")
        XCTAssertNil(PracticeContext.examples("آب", learned: learned.filter { $0.key != "w:می‌خواهم" }, letters: letters).first)
        XCTAssertNil(PracticeContext.examples("سیب", learned: p.reviews, letters: letters.subtracting(["آ"])).first)
        XCTAssertEqual(PracticeContext.examples("سیب", learned: p.reviews, letters: letters).first?.text, "آبِ سیب")
    }

    func testWholeWordsMatchWithoutConfusingPrefixesOrBreakingHalfSpaces() {
        let words = PracticeContext.words(in: "بابا، دوستِ من! آب می‌خواهم.")
        XCTAssertEqual(words, ["بابا", "دوست", "من", "آب", "می‌خواهم"])
        XCTAssertFalse(words.contains("با"))
        XCTAssertFalse(words.contains("خواهم"))
    }

    func testExampleRequiresDueMissAndCompletedSource() throws {
        var p = try learner(2)
        let dad = try word("بابا")
        p.record(reviewOf: "w:بابا", success: false, now: later)
        let whenDue = try XCTUnwrap(p.reviews["w:بابا"]?.due)
        XCTAssertEqual(p.practiceExample(for: dad, now: whenDue)?.text, "با بابا")
        let closing = try XCTUnwrap(p.nextSession())
        p.complete(closing, readings: [:], now: later)
        XCTAssertNil(p.practiceExample(for: dad, now: later))
        XCTAssertEqual(p.practiceExample(for: dad, now: whenDue)?.text, closing.closingLine?.text)
        p.record(reviewOf: "w:بابا", success: true, now: whenDue)
        XCTAssertNil(p.practiceExample(for: dad, now: whenDue.addingTimeInterval(10 * 86_400)))
    }

    func testCompletedMessageCanSupportReviewWithoutUnlockingTheNextOne() throws {
        var p = try learner(24)
        let water = try word("آب")
        p.record(reviewOf: "w:آب", success: false, now: later)
        let due = try XCTUnwrap(p.reviews["w:آب"]?.due)
        XCTAssertEqual(p.practiceExample(for: water, now: due)?.text, "آبِ سیب")
        for _ in 0..<2 {
            let message = try XCTUnwrap(p.nextCoreReading)
            XCTAssertTrue(p.finishReading(message, hasPlus: true, now: later))
        }
        let before = p
        let second = try XCTUnwrap(ReadingCatalog.passage("p01s2"))
        XCTAssertEqual(p.practiceExample(for: water, now: due)?.text, second.text)
        XCTAssertTrue(p.canRead(second, hasPlus: false))
        XCTAssertFalse(p.canRead(try XCTUnwrap(p.nextCoreReading), hasPlus: false))
        XCTAssertEqual(p, before)
    }

    func testOnlyAnotherConfirmedMissRotatesTheExample() throws {
        var p = try learner(24)
        let water = try word("آب")
        let id = "w:آب"
        p.record(reviewOf: id, success: false, now: later)
        let firstDue = try XCTUnwrap(p.reviews[id]?.due)
        let first = try XCTUnwrap(p.practiceExample(for: water, now: firstDue))
        let encoded = try JSONEncoder().encode(p)
        p = try JSONDecoder().decode(LearnerProgress.self, from: encoded)
        XCTAssertEqual(first, p.practiceExample(for: water, now: firstDue))
        p.record(reviewOf: id, success: false, now: firstDue)
        p.record(reviewOf: id, success: false, now: firstDue)
        let secondDue = try XCTUnwrap(p.reviews[id]?.due)
        let second = try XCTUnwrap(p.practiceExample(for: water, now: secondDue))
        XCTAssertNotEqual(first.text, second.text)
        p.record(reviewOf: id, success: false, now: secondDue)
        let thirdDue = try XCTUnwrap(p.reviews[id]?.due)
        XCTAssertEqual(p.practiceExample(for: water, now: thirdDue), first)
        p.record(reviewOf: id, success: true, now: thirdDue)
        XCTAssertNil(p.practiceTurns[id])
    }

    func testExtraPrioritizesUnfinishedThenMatchedWordWithoutMovingCore() throws {
        var p = try learner(24)
        for _ in 0..<2 {
            let main = try XCTUnwrap(p.nextCoreReading)
            XCTAssertTrue(p.finishReading(main, hasPlus: true, now: today))
        }
        let initial = try XCTUnwrap(p.suggestedExtra(now: today))
        XCTAssertEqual(initial.id, "p01s4")
        p.record(reviewOf: "w:قند", success: false, now: later)
        let due = try XCTUnwrap(p.reviews["w:قند"]?.due)
        XCTAssertEqual(p.suggestedExtra(now: later), initial)
        let selected = try XCTUnwrap(p.suggestedExtra(now: due))
        XCTAssertEqual(selected.id, "p01s5")
        XCTAssertEqual(p.nextCoreReading?.id, "p01s3")
        XCTAssertFalse(p.canRead(selected, hasPlus: false))
        _ = try XCTUnwrap(p.beginReading(initial, hasPlus: true, now: due))
        XCTAssertEqual(p.suggestedExtra(now: due), initial)
        XCTAssertEqual(p.availableExtras.map(\.id), ["p01s4", "p01s5"])
    }
}
