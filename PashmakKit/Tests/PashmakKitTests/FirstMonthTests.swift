import Foundation
import XCTest
@testable import PashmakKit

final class FirstMonthTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private func base(_ count: Int = 24) throws -> LearnerProgress {
        var p = LearnerProgress()
        p.reason = .family
        for _ in 0..<count {
            let session = try XCTUnwrap(p.nextSession())
            p.complete(session, now: start)
        }
        return p
    }

    func testPreviewIsFirstPaidOnlyAndPreservesTheEightEndings() throws {
        for goal in Reason.allCases {
            var progress = LearnerProgress()
            progress.reason = goal
            var lines: [Line] = []
            for index in 1...24 {
                let plan = try XCTUnwrap(progress.nextSession())
                let known = Set(progress.learnedLetters + plan.newLetters)
                let line = CoursePrompts.finalLine(for: plan, known: known)
                if index == 7 {
                    XCTAssertFalse(Access.isOpen(plan, hasPlus: false))
                    XCTAssertEqual(line, CoursePrompts.preview)
                    XCTAssertTrue(Script.isReadable(CoursePrompts.preview.text, with: known))
                    XCTAssertNil(CoursePrompts.finalLine(for: plan, known: []))
                } else {
                    XCTAssertEqual(line, plan.closingLine)
                    if let line { lines.append(line) }
                }
                progress.complete(plan, now: start)
            }
            XCTAssertEqual(lines, Curriculum.units.map(\.line))
            XCTAssertEqual(progress.reviews.count, 124)
        }
    }

    func testFirstThirtyWorkDaysDoNotRequireCalendarUnlocks() throws {
        var progress = try base()
        for (offset, reading) in ReadingCatalog.all.prefix(6).enumerated() {
            let now = start.addingTimeInterval(Double(offset + 1) * 86_400)
            XCTAssertTrue(progress.finishReading(reading, hasPlus: true, now: now))
        }
        XCTAssertEqual(progress.finishedReadings, ["p01s1", "p01s4", "p01s2", "p01s5", "p01s3", "p01s6"])
        XCTAssertEqual(progress.nextCoreReading?.id, "p02s1")
        XCTAssertEqual(progress.nextExtraReading?.id, "p01s7")
        XCTAssertEqual(progress.sessionDates.count, 30)
        XCTAssertEqual(progress.completedSessions.count, 24)
        XCTAssertEqual(progress.reviews.count, 124)
    }

    func testResumeWarmUpOnlyFinishesOriginalBatchAndReplaysNeverChargeIt() throws {
        var p = try base()
        let first = try XCTUnwrap(p.nextCoreReading)
        let now = start.addingTimeInterval(3 * 86_400)
        XCTAssertNil(p.beginReading(first, hasPlus: false, now: now))
        XCTAssertNil(p.readingDraft)
        let warm = try XCTUnwrap(p.beginReading(first, hasPlus: true, now: now))
        XCTAssertEqual(warm.count, 4)
        for item in warm.prefix(2) { p.record(reviewOf: item.id, success: true, now: now) }
        let data = try JSONEncoder().encode(p)
        var restored = try JSONDecoder().decode(LearnerProgress.self, from: data)
        let pending = try XCTUnwrap(restored.beginReading(first, hasPlus: true, now: now))
        XCTAssertEqual(pending.map(\.id), Array(warm.suffix(2)).map(\.id))
        for item in pending { restored.record(reviewOf: item.id, success: false, now: now) }
        XCTAssertEqual(restored.beginReading(first, hasPlus: true, now: now), [])
        XCTAssertFalse(restored.finishReading(first, hasPlus: false))
        XCTAssertTrue(restored.finishReading(first, hasPlus: true))
        XCTAssertNil(restored.readingDraft)
        let before = restored
        XCTAssertEqual(restored.beginReading(first, hasPlus: false, now: now), [])
        XCTAssertEqual(restored, before)
    }

    func testReadingMetadataDoesNotResetBaseCourse() throws {
        let p = try base()
        let data = try JSONEncoder().encode(p)
        var raw = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        raw["readingDraft"] = "old"
        raw["finishedReadings"] = 2
        let recovered = try JSONDecoder().decode(LearnerProgress.self, from: JSONSerialization.data(withJSONObject: raw))
        XCTAssertEqual(recovered.completedSessions, p.completedSessions)
        XCTAssertEqual(recovered.reviews, p.reviews)
        XCTAssertTrue(recovered.finishedReadings.isEmpty)
        XCTAssertNil(recovered.readingDraft)
    }

    func testBreadMissCanReturnWithoutChangingTheStage() throws {
        var p = try base(5)
        let closing = try XCTUnwrap(p.nextSession())
        let bread = try XCTUnwrap(p.reviews["w:نان"])
        XCTAssertTrue(p.readingWords(for: closing).contains { $0.text == "نان" })
        p.complete(closing, readings: ["نان": false], now: start)
        XCTAssertEqual(p.reviews["w:نان"]?.due, start)
        XCTAssertEqual(p.reviews["w:نان"]?.stage, bread.stage)
    }

    func testCatalogIsCompleteAndUsesKnownLetters() {
        XCTAssertEqual(ReadingCatalog.all.count, 112)
        XCTAssertEqual(Set(ReadingCatalog.all.map(\.id)).count, 112)
        XCTAssertEqual(Set(ReadingCatalog.all.map(\.text)).count, 112)
        for index in 1...16 {
            let items = ReadingCatalog.all.filter { $0.set == index }
            XCTAssertEqual(items.map(\.session), [1,4,2,5,3,6,7])
            for item in items {
                XCTAssertFalse([item.meaning, item.meaningTR, item.latin, item.spokenLatin,
                                item.prompt, item.promptTR].contains(""))
                XCTAssertTrue(Script.isReadable(item.text, with: Set(Curriculum.allLetters)))
                XCTAssertTrue(Script.isReadable(item.spoken, with: Set(Curriculum.allLetters)))
                XCTAssertEqual(ReadingCatalog.passage(item.id), item)
            }
        }
    }
}
