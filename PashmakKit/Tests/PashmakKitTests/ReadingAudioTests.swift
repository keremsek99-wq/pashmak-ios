import XCTest
@testable import PashmakKit

final class ReadingAudioTests: XCTestCase {
    func testEveryPostCourseReadingCanCompareFormsAndDefaultsToConversation() {
        XCTAssertEqual(ReadingCatalog.all.count, 112)
        var scripts = Set<String>()
        for p in ReadingCatalog.all {
            let line = Line(p.text, p.meaning, tr: p.meaningTR, spoken: p.spoken)
            let full = ReadingAudio(line) { _ in true }
            XCTAssertTrue(full.canCompare, p.id)
            XCTAssertEqual(full.written, p.text)
            XCTAssertEqual(full.spoken, p.spoken)
            XCTAssertEqual(full.preferred, p.spoken)
            scripts.insert(p.text)
            scripts.insert(p.spoken)
        }
        XCTAssertEqual(scripts.count, 224)
    }

    func testPartialAndMissingDownloadsNeverPointToUnavailableClips() {
        for p in ReadingCatalog.all {
            let line = Line(p.text, p.meaning, tr: p.meaningTR, spoken: p.spoken)
            let writtenOnly = ReadingAudio(line) { $0 == p.text }
            let spokenOnly = ReadingAudio(line) { $0 == p.spoken }
            let none = ReadingAudio(line) { _ in false }
            XCTAssertEqual(writtenOnly.preferred, p.text)
            XCTAssertEqual(spokenOnly.preferred, p.spoken)
            XCTAssertNil(none.preferred)
            for item in [writtenOnly, spokenOnly, none] {
                XCTAssertFalse(item.canCompare)
            }
        }
    }

    func testShortPreviewAndIdenticalFormsHaveOneControl() {
        let preview = ReadingAudio(CoursePrompts.preview) { _ in true }
        XCTAssertFalse(preview.canCompare)
        XCTAssertEqual(preview.preferred, CoursePrompts.preview.text)
        let same = Line("سلام", "Hello", tr: "Selam", spoken: "سلام")
        let audio = ReadingAudio(same) { _ in true }
        XCTAssertFalse(audio.canCompare)
        XCTAssertNil(audio.spoken)
    }

    func testSwitchingFormsKeepsVoiceAndRepeatingChangesIt() {
        var voice = ReadingVoice()
        let p = ReadingCatalog.all[0]
        XCTAssertFalse(voice.useAlternate(for: p.spoken))
        XCTAssertFalse(voice.useAlternate(for: p.text))
        XCTAssertTrue(voice.useAlternate(for: p.text))
        XCTAssertTrue(voice.useAlternate(for: p.spoken))
        XCTAssertFalse(voice.useAlternate(for: p.spoken))
        XCTAssertFalse(voice.useAlternate(for: p.text))
    }
}
