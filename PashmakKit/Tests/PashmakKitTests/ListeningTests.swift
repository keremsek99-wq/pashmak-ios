import Foundation
import XCTest
@testable import PashmakKit

final class ListeningTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let week: TimeInterval = 7 * 86_400

    private func learner(messages: Int = 1) throws -> LearnerProgress {
        var p = LearnerProgress()
        for _ in 0..<24 {
            let next = try XCTUnwrap(p.nextSession())
            p.complete(next, now: start)
        }
        for message in ReadingCatalog.all.prefix(messages) {
            XCTAssertTrue(p.finishReading(message, hasPlus: true, now: start))
        }
        return p
    }

    private func onePair(_ p: LearnerProgress, _ date: Date) -> [ListeningCard] {
        p.listeningRound(now: date) { ["یک", "دو"].contains($0) }
    }

    private func restart(_ p: LearnerProgress) throws -> LearnerProgress {
        try JSONDecoder().decode(LearnerProgress.self, from: JSONEncoder().encode(p))
    }

    func testV7SaveDoesNotNeedListeningDataOrLoseItsArchive() throws {
        var old = try learner(messages: 84)
        let capstone = try XCTUnwrap(ReadingCatalog.passage("p12s7"))
        let task = try XCTUnwrap(old.replyPractice(for: capstone))
        XCTAssertTrue(old.finishReplay(capstone, showing: task))
        let data = try JSONEncoder().encode(old)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "listeningHistory")
        let saved = try JSONSerialization.data(withJSONObject: object)
        let p = try JSONDecoder().decode(LearnerProgress.self, from: saved)
        XCTAssertEqual(old, p)
        XCTAssertEqual(p.pastReadings.count, 84)
        XCTAssertEqual(p.nextCoreReading?.id, "p13s1")
        XCTAssertTrue(p.pastReadings.allSatisfy { p.canRead($0, hasPlus: false) })
        XCTAssertEqual(p.delayedListening.total, 0)
        object["listeningHistory"] = ["unknown": 13]
        let damaged = try JSONSerialization.data(withJSONObject: object)
        XCTAssertEqual(try JSONDecoder().decode(LearnerProgress.self, from: damaged), old)
    }

    func testNoExerciseWithoutAnArchiveOrACompletePlayablePair() throws {
        let initial = try learner(messages: 0)
        XCTAssertFalse(initial.canListen { _ in true })
        XCTAssertTrue(initial.listeningRound { _ in true }.isEmpty)
        var p = try learner()
        XCTAssertTrue(p.canListen { _ in true })
        XCTAssertFalse(p.canListen { $0 == "یک" })
        XCTAssertTrue(p.listeningRound { _ in false }.isEmpty)
        XCTAssertEqual(onePair(p, start).count, 1)
        p.reviews.removeValue(forKey: "w:دو")
        XCTAssertTrue(onePair(p, start).isEmpty)
        p.completedSessions.removeLast()
        XCTAssertFalse(p.canListen { _ in true })
    }

    func testEveryTargetHasTwoDistinctMeaningsAndNoRepeatBeforeDue() throws {
        var p = try learner()
        var seen = Set<String>()
        for _ in 0..<48 {
            let round = p.listeningRound(now: start) { _ in true }
            if round.isEmpty { break }
            XCTAssertLessThanOrEqual(round.count, 4)
            XCTAssertEqual(Set(round.flatMap { $0.options.map(\.text) }).count, round.count * 2)
            for card in round {
                XCTAssertTrue(seen.insert(card.target.text).inserted)
                XCTAssertNotNil(Pronunciation.of(card.target.text))
                XCTAssertNotNil(p.listeningExample(for: card.target))
                XCTAssertEqual(Set(card.options.map(\.meaning)).count, 2)
                XCTAssertEqual(Set(card.options.map(\.meaningTR)).count, 2)
                XCTAssertTrue(p.answerListening(card, choice: card.target, now: start))
            }
        }
        XCTAssertEqual(seen.count, 48)
        XCTAssertEqual(p.listeningHistory.count, seen.count)
        XCTAssertTrue(p.listeningRound(now: start.addingTimeInterval(week - 1)) { _ in true }.isEmpty)
        XCTAssertEqual(p.listeningRound(now: start.addingTimeInterval(week)) { _ in true }.count, 4)
    }

    func testExitAndDoubleTapNeverChangeTheLessonOrWarmUp() throws {
        var p = try learner()
        let active = try XCTUnwrap(p.nextCoreReading)
        let now = start.addingTimeInterval(3 * 86_400)
        XCTAssertNotNil(p.beginReading(active, hasPlus: true, now: now))
        let before = p
        let round = p.listeningRound(now: now) { _ in true }
        XCTAssertEqual(round.count, 4)
        let card = try XCTUnwrap(round.first)
        let outside = try XCTUnwrap(round.last).target
        XCTAssertEqual(try restart(p), before)
        XCTAssertFalse(p.answerListening(card, choice: outside, now: now))
        XCTAssertTrue(p.answerListening(card, choice: card.target, now: now))
        p = try restart(p)
        let other = try XCTUnwrap(card.options.first { $0 != card.target })
        XCTAssertFalse(p.answerListening(card, choice: other, now: now.addingTimeInterval(week)))
        XCTAssertEqual(p.listeningHistory.count, 1)
        XCTAssertEqual(p.listeningHistory[card.target.text]?.correct, true)
        p.listeningHistory.removeAll()
        XCTAssertEqual(p, before)
    }

    func testFailedFirstChoiceDoesNotProduceADelayedScore() throws {
        var p = try learner()
        let first = try XCTUnwrap(onePair(p, start).first)
        let wrong = try XCTUnwrap(first.options.first { $0 != first.target })
        XCTAssertTrue(p.answerListening(first, choice: wrong, now: start))
        XCTAssertEqual(onePair(p, start.addingTimeInterval(86_399)).first?.target, wrong)
        let tomorrow = start.addingTimeInterval(86_400)
        let retry = try XCTUnwrap(onePair(p, tomorrow).first)
        XCTAssertEqual(retry.target, first.target)
        XCTAssertFalse(p.answerListening(retry, choice: retry.target, now: start))
        XCTAssertTrue(p.answerListening(retry, choice: retry.target, now: tomorrow))
        XCTAssertEqual(p.delayedListening.total, 0)
        let delayed = try XCTUnwrap(onePair(p, tomorrow.addingTimeInterval(week)).first)
        XCTAssertTrue(p.answerListening(delayed, choice: wrong, now: tomorrow.addingTimeInterval(week)))
        XCTAssertEqual(p.delayedListening.total, 1)
        XCTAssertEqual(p.delayedListening.correct, 0)
    }

    func testWeekBoundaryUsesLatestDelayedChoicePerWord() throws {
        var p = try learner()
        let first = try XCTUnwrap(onePair(p, start).first)
        let wrong = try XCTUnwrap(first.options.first { $0 != first.target })
        XCTAssertTrue(p.answerListening(first, choice: first.target, now: start))
        XCTAssertEqual(p.delayedListening.total, 0)
        XCTAssertEqual(onePair(p, start.addingTimeInterval(week - 1)).first?.target, wrong)
        let next = try XCTUnwrap(onePair(p, start.addingTimeInterval(week)).first)
        XCTAssertEqual(next.target, first.target)
        XCTAssertTrue(p.answerListening(next, choice: next.target, now: start.addingTimeInterval(week)))
        p = try restart(p)
        XCTAssertEqual(p.delayedListening.correct, 1)
        let later = start.addingTimeInterval(week * 3)
        let again = try XCTUnwrap(onePair(p, later).first)
        XCTAssertTrue(p.answerListening(again, choice: wrong, now: later))
        XCTAssertEqual(p.delayedListening.total, 1)
        XCTAssertEqual(p.delayedListening.correct, 0)
    }

    func testUnseenOrLockedMessageCannotAppearAsAnExample() throws {
        let p = try learner()
        let first = try XCTUnwrap(ReadingCatalog.passage("p01s1"))
        let tea = try XCTUnwrap(Listening.words["چای"])
        XCTAssertEqual(p.listeningExample(for: tea)?.text, first.text)
        let water = try XCTUnwrap(Listening.words["آب"])
        let example = try XCTUnwrap(p.listeningExample(for: water))
        XCTAssertFalse(ReadingCatalog.all.dropFirst().contains { $0.text == example.text })
    }
}
