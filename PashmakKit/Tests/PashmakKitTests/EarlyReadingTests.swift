import Foundation
import XCTest
@testable import PashmakKit

final class EarlyReadingTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testBuildAndReadUseTheSameGoalAndKeepTheNewExample() {
        for reason in Reason.allCases {
            var progress = LearnerProgress()
            progress.reason = reason
            let second = Curriculum.sessions(for: 1, reason: reason)[1]
            let expected: String
            switch reason {
            case .family: expected = "مامان"
            case .partner: expected = "ما"
            case .travel: expected = "نان"
            case .poetry: expected = "مامان"
            }
            XCTAssertEqual(progress.buildWords(for: second).first?.text, expected)
            XCTAssertEqual(progress.lessonWords(for: second).first?.text, expected)
            if reason == .partner {
                XCTAssertEqual(progress.buildWords(for: second).map(\.text), ["ما", "من"])
            }
            if reason == .poetry {
                let fifth = Curriculum.sessions(for: 2, reason: reason)[1]
                XCTAssertEqual(progress.buildWords(for: fifth).map(\.text), ["ماه", "راه"])
            }
            for (unit, index, example) in [(2, 0, "برادر"), (2, 1, "راه"), (4, 1, "سلام"), (7, 1, "صبح"), (8, 0, "حاضر")] {
                let lesson = Curriculum.sessions(for: unit, reason: reason)[index]
                XCTAssertTrue(progress.buildWords(for: lesson).contains { $0.text == example })
                XCTAssertTrue(progress.lessonWords(for: lesson).contains { $0.text == example })
                XCTAssertEqual(progress.lessonWords(for: lesson).first, lesson.words.first)
            }
        }
    }

    func testBreadIsOnlyARepeatAndNeverCountsTwice() throws {
        for reason in Reason.allCases {
            var progress = LearnerProgress()
            progress.reason = reason
            for _ in 0..<5 {
                let lesson = try XCTUnwrap(progress.nextSession())
                progress.complete(lesson, now: start)
            }
            let last = try XCTUnwrap(progress.nextSession())
            let key = "w:نان"
            let review = try XCTUnwrap(progress.reviews[key])
            let normal = progress.lessonWords(for: last)
            let warmed = progress.lessonWords(for: last, reviewIDs: [key])
            XCTAssertEqual(normal.count, 7)
            XCTAssertEqual(normal.last?.text, "نان")
            XCTAssertEqual(normal.last?.spokenShown(knowing: Set(progress.learnedLetters)), "نون")
            XCTAssertEqual(Array(normal.dropLast()), Array(warmed.dropLast()))
            XCTAssertFalse(warmed.contains { $0.text == "نان" })
            let replaced = try XCTUnwrap(warmed.last)
            XCTAssertNotNil(progress.reviews["w:\(replaced.text)"])
            XCTAssertEqual(normal, progress.lessonWords(for: last, reviewIDs: ["w:مامان"]))
            let responses = Dictionary(uniqueKeysWithValues: normal.map { ($0.text, true) })
            progress.complete(last, readings: responses, now: review.due)
            XCTAssertEqual(progress.reviews[key], review)
            XCTAssertEqual(progress.reviews.values.filter { $0.kind == .word }.count, 20)
        }
    }

    func testNoBreadIfMissingOlderProgressOrNoSpareRepeat() {
        var progress = LearnerProgress()
        let closing = Curriculum.sessions(for: 2)[2]
        for plan in Curriculum.sessions(for: 1) { progress.complete(plan, now: start) }
        progress.complete(Curriculum.sessions(for: 2)[0], now: start)
        // A migrated record can have room for a repeat but lack vav.
        progress.reviews["w:ماه"] = ReviewSchedule.newItem(id: "w:ماه", kind: .word, now: start)
        XCTAssertFalse(progress.lessonWords(for: closing).contains { $0.text == "نان" })
        progress.complete(Curriculum.sessions(for: 2)[1], now: start)
        XCTAssertEqual(progress.lessonWords(for: closing).last?.text, "نان")
        let full = progress
        progress.reviews.removeValue(forKey: "w:نان")
        XCTAssertFalse(progress.lessonWords(for: closing).contains { $0.text == "نان" })
        progress = full
        for word in closing.words { progress.reviews.removeValue(forKey: "w:\(word.text)") }
        XCTAssertEqual(progress.lessonWords(for: closing), Array(closing.words.prefix(7)))
    }

    func testAllGoalsAndChangesWithinEveryUnitPreserveTheCourse() {
        var atStart = LearnerProgress()
        for unit in Curriculum.units {
            for first in Reason.allCases {
                for second in Reason.allCases {
                    for last in Reason.allCases {
                        var progress = atStart
                        for (index, reason) in [first, second, last].enumerated() {
                            progress.reason = reason
                            let plan = Curriculum.sessions(for: unit.id, reason: reason)[index]
                            let building = progress.buildWords(for: plan)
                            let reading = progress.lessonWords(for: plan)
                            XCTAssertEqual(building.count, index == 2 ? 3 : 2)
                            XCTAssertEqual(reading.count, min(plan.words.count, index == 2 ? 7 : 5))
                            XCTAssertEqual(Set(reading.map(\.text)).count, reading.count)
                            let known = Set(progress.learnedLetters + plan.newLetters)
                            XCTAssertTrue((building + reading).allSatisfy { Script.isReadable($0.text, with: known) })
                            progress.complete(plan, now: start)
                        }
                        XCTAssertTrue(unit.words.allSatisfy { progress.reviews["w:\($0.text)"] != nil })
                    }
                }
            }
            for plan in Curriculum.sessions(for: unit.id) { atStart.complete(plan, now: start) }
        }
    }
}
