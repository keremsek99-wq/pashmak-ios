import Foundation
import XCTest
@testable import PashmakKit

final class ReadingReplyTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func graduate(_ count: Int) throws -> LearnerProgress {
        var p = LearnerProgress()
        for _ in 0..<24 {
            let plan = try XCTUnwrap(p.nextSession())
            p.complete(plan, now: now)
        }
        for reading in ReadingCatalog.all.prefix(count) {
            XCTAssertTrue(p.finishReading(reading, hasPlus: true, now: now))
        }
        return p
    }

    private func restart(_ p: LearnerProgress) throws -> LearnerProgress {
        try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
    }

    func testEachCapstoneHasOneOriginalSampleComposedOfFamiliarWords() throws {
        var known = Set(Curriculum.units.flatMap(\.words).map(\.text))
        for unit in Curriculum.units { known.formUnion(PracticeContext.words(in: unit.line.text)) }
        var samples = Set<String>()
        for reading in ReadingCatalog.all {
            if reading.session <= 2 { known.formUnion(PracticeContext.words(in: reading.text)) }
            guard reading.session == 3 || reading.session == 7 else {
                XCTAssertNil(ReadingReply.forPassage(reading))
                continue
            }
            let reply = try XCTUnwrap(ReadingReply.forPassage(reading))
            XCTAssertEqual(reply.source, reading.text)
            XCTAssertTrue(samples.insert(reply.text).inserted)
            XCTAssertTrue(PracticeContext.words(in: reply.text).isSubset(of: known), reading.id)
            XCTAssertTrue(Script.isReadable(reply.text, with: Set(Curriculum.allLetters)))
            XCTAssertTrue(reply.prompt.hasSuffix("?") && reply.promptTR.hasSuffix("?"))
            XCTAssertFalse([reply.text, reply.latin, reply.meaning, reply.meaningTR].contains(""))
        }
        XCTAssertEqual(samples.count, 32)
    }

    func testV6SaveRetainsAllReadingsAndStartsAtSetNine() throws {
        let old = try graduate(56)
        let data = try JSONEncoder().encode(old)
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        fields.removeValue(forKey: "detailReplayNext")
        let v6 = try JSONSerialization.data(withJSONObject: fields)
        var p = try JSONDecoder().decode(LearnerProgress.self, from: v6)
        XCTAssertEqual(p, old)
        XCTAssertEqual(p.pastReadings.count, 56)
        XCTAssertEqual(p.pastReadings.compactMap { p.replyPractice(for: $0) }.count, 16)
        let next = try XCTUnwrap(p.nextCoreReading)
        XCTAssertEqual(next.id, "p09s1")
        XCTAssertFalse(p.canRead(next, hasPlus: false))
        XCTAssertTrue(p.finishReading(next, hasPlus: true, now: now))
        XCTAssertEqual(p.nextCoreReading?.id, "p09s2")
        XCTAssertEqual(p.nextExtraReading?.id, "p09s4")
    }

    func testIndependentRotationOnlyOnDoneWithoutReviewOrSessionCredit() throws {
        var p = try graduate(112)
        let first = try XCTUnwrap(ReadingCatalog.passage("p09s3"))
        let other = try XCTUnwrap(ReadingCatalog.passage("p09s7"))
        let reply = try XCTUnwrap(p.replyPractice(for: first))
        let second = try XCTUnwrap(p.replyPractice(for: other))
        let before = p
        XCTAssertEqual(p.sessionDates.count, 136)
        XCTAssertEqual(p.beginReading(first, hasPlus: false, now: now), [])
        p = try restart(p)
        XCTAssertEqual(p, before)
        XCTAssertFalse(p.finishReplay(first, showing: second))
        XCTAssertFalse(p.finishReplay(first, showing: nil))
        XCTAssertTrue(p.finishReplay(first, showing: reply))
        XCTAssertFalse(p.finishReplay(first, showing: reply))
        p = try restart(p)
        XCTAssertNil(p.replyPractice(for: first))
        XCTAssertEqual(p.replyPractice(for: other), second)
        XCTAssertEqual(p.reviews, before.reviews)
        XCTAssertEqual(p.sessionDates, before.sessionDates)
        XCTAssertEqual(p.practiceIDs, before.practiceIDs)
        XCTAssertEqual(p.finishedReadings, before.finishedReadings)
        XCTAssertTrue(p.finishReplay(first, showing: nil))
        XCTAssertFalse(p.finishReplay(first, showing: nil))
        XCTAssertEqual(p.replyPractice(for: first), reply)
        XCTAssertEqual(p, before)
    }

    func testUnfinishedCapstoneAndOtherDraftStayUntouched() throws {
        var p = try graduate(54)
        let last = try XCTUnwrap(ReadingCatalog.passage("p08s7"))
        let previous = try XCTUnwrap(ReadingCatalog.passage("p08s3"))
        let active = try XCTUnwrap(p.nextCoreReading)
        XCTAssertEqual(active.id, "p09s1")
        let later = now.addingTimeInterval(3 * 86_400)
        XCTAssertNotNil(p.beginReading(active, hasPlus: true, now: later))
        let drafts = p.readingDrafts
        let unavailable = try XCTUnwrap(ReadingReply.forPassage(last))
        XCTAssertNil(p.replyPractice(for: last))
        XCTAssertFalse(p.finishReplay(last, showing: unavailable))
        let eligible = try XCTUnwrap(p.replyPractice(for: previous))
        XCTAssertTrue(p.finishReplay(previous, showing: eligible))
        XCTAssertEqual(p.readingDrafts, drafts)
        XCTAssertEqual(p.nextCoreReading, active)
        XCTAssertTrue(p.canRead(previous, hasPlus: false))
    }

    func testCorruptOrUnknownFlagsCannotUnlockContent() throws {
        var p = try graduate(7)
        p.detailReplayNext = ["not-a-reading", "p01s1", "p01s3", "p12s7"]
        p = try restart(p)
        XCTAssertEqual(p.detailReplayNext, ["p01s3"])
        let later = try XCTUnwrap(ReadingCatalog.passage("p12s7"))
        XCTAssertNil(p.replyPractice(for: later))
        XCTAssertFalse(p.canRead(later, hasPlus: true))
        let data = try JSONEncoder().encode(p)
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        fields["detailReplayNext"] = 42
        let repaired = try JSONDecoder().decode(LearnerProgress.self, from: JSONSerialization.data(withJSONObject: fields))
        XCTAssertTrue(repaired.detailReplayNext.isEmpty)
        XCTAssertEqual(repaired.finishedReadings, p.finishedReadings)
        XCTAssertEqual(repaired.completedSessions, p.completedSessions)
        XCTAssertEqual(repaired.reviews, p.reviews)
    }

    func testRevisedSourceCannotDisplayOldReply() throws {
        let original = try XCTUnwrap(ReadingCatalog.passage("p01s3"))
        let changed = ReadingPassage(id: original.id, set: original.set, session: original.session,
                                     text: "سلام", spoken: original.spoken, meaning: original.meaning,
                                     meaningTR: original.meaningTR, latin: original.latin,
                                     spokenLatin: original.spokenLatin, prompt: original.prompt,
                                     promptTR: original.promptTR)
        XCTAssertNil(ReadingReply.forPassage(changed))
        var p = try graduate(7)
        XCTAssertFalse(p.finishReplay(changed, showing: ReadingReply.forPassage(original)))
        p.completedSessions.removeLast()
        XCTAssertNil(p.replyPractice(for: original))
        XCTAssertFalse(p.finishReplay(original, showing: ReadingReply.forPassage(original)))
    }
}
