import Foundation
import XCTest
@testable import PashmakKit

final class ReadingCuesContentTests: XCTestCase {
    func testEveryWrittenMessageHasAnExactCueAndDistinctReplayQuestion() throws {
        var english = Set<String>()
        var turkish = Set<String>()
        for passage in ReadingCatalog.all {
            let cue = try XCTUnwrap(ReadingFocus.forPassage(passage), passage.id)
            XCTAssertFalse(cue.quote.isEmpty)
            XCTAssertTrue(passage.text.contains(cue.quote), passage.id)
            XCTAssertNotEqual(cue.quote, passage.text)
            XCTAssertNotEqual(cue.replayPrompt, passage.prompt)
            XCTAssertNotEqual(cue.replayPromptTR, passage.promptTR)
            XCTAssertTrue(english.insert(cue.replayPrompt).inserted)
            XCTAssertTrue(turkish.insert(cue.replayPromptTR).inserted)
            for question in [cue.replayPrompt, cue.replayPromptTR] {
                XCTAssertTrue(question.hasSuffix("?"), passage.id)
                XCTAssertFalse(question.contains(cue.quote), passage.id)
            }
            for note in [cue.note, cue.noteTR] {
                XCTAssertTrue((1...85).contains(note.count), passage.id)
                XCTAssertFalse(note.contains(cue.quote), passage.id)
            }
        }
        XCTAssertEqual(english.count, 112)
        XCTAssertEqual(turkish.count, 112)
    }

    func testMissingIDOrRevisedTextCannotShowAnUnrelatedCue() throws {
        let known = try XCTUnwrap(ReadingCatalog.passage("p01s1"))
        let other = try XCTUnwrap(ReadingCatalog.passage("p04s7"))
        func with(id: String, text: String) -> ReadingPassage {
            ReadingPassage(id: id, set: known.set, session: known.session, text: text,
                           spoken: known.spoken, meaning: known.meaning, meaningTR: known.meaningTR,
                           latin: known.latin, spokenLatin: known.spokenLatin,
                           prompt: known.prompt, promptTR: known.promptTR)
        }
        XCTAssertNil(ReadingFocus.forPassage(with(id: "retired", text: known.text)))
        XCTAssertNil(ReadingFocus.forPassage(with(id: known.id, text: other.text)))
    }
}
