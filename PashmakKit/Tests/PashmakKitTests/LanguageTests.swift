import XCTest
@testable import PashmakKit

final class LanguageTests: XCTestCase {
    private let added: [AppLanguage] = [.de, .ru, .es, .fr]

    func testDetectsTheFirstSupportedLanguage() {
        XCTAssertEqual(AppLanguage.detect(["de-AT", "en-US"]), .de)
        XCTAssertEqual(AppLanguage.detect(["it-IT", "fr-CA"]), .fr)
        XCTAssertEqual(AppLanguage.detect(["ru"]), .ru)
        XCTAssertEqual(AppLanguage.detect(["es-419"]), .es)
        XCTAssertEqual(AppLanguage.detect(["tr-TR"]), .tr)
        XCTAssertEqual(AppLanguage.detect(["fa-IR", "ja-JP"]), .en)
        XCTAssertEqual(AppLanguage.detect([]), .en)
    }

    func testEnglishAndTurkishComeFromTheSource() {
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .en), "bread")
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .tr), "ekmek")
    }

    func testAddedLanguagesTranslate() {
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .de), "Brot")
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .ru), "хлеб")
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .es), "pan")
        XCTAssertEqual(Localized.pick("bread", "ekmek", in: .fr), "pain")
    }

    func testUnknownTextFallsBackToEnglish() {
        XCTAssertEqual(Localized.pick("not in any table", "hiçbir tabloda yok", in: .de), "not in any table")
    }

    func testEveryCourseTextHasAllLanguages() {
        var texts: [String] = []
        for unit in Curriculum.units {
            texts += unit.words.map(\.meaning)
            texts.append(unit.line.meaning)
        }
        texts.append(Curriculum.firstWord.meaning)
        texts += Nowruz.haftSin.map(\.meaning)
        texts += [Nowruz.greeting.meaning, Nowruz.newYear.meaning, CoursePrompts.preview.meaning]
        texts += PracticePhrase.all.map(\.meaning)
        for passage in ReadingCatalog.all {
            texts += [passage.meaning, passage.prompt]
            if let focus = ReadingFocus.forPassage(passage) { texts += [focus.note, focus.replayPrompt] }
            if let reply = ReadingReply.forPassage(passage) { texts += [reply.prompt, reply.meaning] }
        }
        for set in Set(ReadingCatalog.all.map(\.set)) {
            texts.append(ReadingCatalog.title(for: set, turkish: false))
        }
        XCTAssertGreaterThan(texts.count, 600)
        for language in added {
            XCTAssertEqual(Localized.missing(texts, in: language), [], "\(language)")
        }
    }

    func testRussianCounts() {
        let forms = [(1, "1\u{00A0}буква"), (3, "3\u{00A0}буквы"), (5, "5\u{00A0}букв"), (11, "11\u{00A0}букв"),
                     (12, "12\u{00A0}букв"), (21, "21\u{00A0}буква"), (24, "24\u{00A0}буквы"), (112, "112\u{00A0}букв")]
        for (n, expected) in forms {
            XCTAssertEqual(Localized.russianCount(n, "буква", "буквы", "букв"), expected)
        }
    }

    func testSetTitlesFollowTheLanguage() {
        XCTAssertEqual(ReadingCatalog.title(for: 1, in: .en), "An invitation to tea")
        XCTAssertEqual(ReadingCatalog.title(for: 1, in: .tr), "Çay daveti")
        XCTAssertEqual(ReadingCatalog.title(for: 1, in: .de), "Eine Einladung zum Tee")
    }
}
