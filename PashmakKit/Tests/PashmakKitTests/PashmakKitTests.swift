import XCTest
@testable import PashmakKit

final class ScriptTests: XCTestCase {
    func testAlphabet() {
        XCTAssertEqual(Script.letters.count, 33, "32 letters plus آ")
        XCTAssertEqual(Script.letters.filter { Script.countsAsLetter($0.char) }.count, Script.alphabetSize)
        XCTAssertEqual(Set(Script.letters.map(\.char)).count, Script.letters.count, "no duplicates")
        XCTAssertEqual(Set(Script.letters.filter(\.persianOnly).map(\.char)), Set<Character>(["پ", "چ", "ژ", "گ"]))
    }

    func testPersianNotArabicCodepoints() {
        for letter in Script.letters {
            XCTAssertNotEqual(letter.char, "\u{064A}", "Arabic yeh")
            XCTAssertNotEqual(letter.char, "\u{0643}", "Arabic kaf")
        }
        let everything = Curriculum.units.flatMap { unit in unit.words.map(\.text) + [unit.line.text] }.joined()
        XCTAssertFalse(everything.unicodeScalars.contains { $0.value == 0x064A }, "Arabic yeh in content")
        XCTAssertFalse(everything.unicodeScalars.contains { $0.value == 0x0643 }, "Arabic kaf in content")
    }

    func testNonJoiners() {
        XCTAssertEqual(Script.nonJoining.count, 8)
        XCTAssertFalse(Script.letter("ا")!.joinsNext)
        XCTAssertTrue(Script.letter("ب")!.joinsNext)
        XCTAssertEqual(Script.forms(of: "د"), [.isolated, .final])
        XCTAssertEqual(Script.forms(of: "ب").count, 4)
    }

    func testTilesOfBaba() {
        let tiles = Script.tiles(of: "بابا")
        XCTAssertEqual(tiles.map(\.form), [.initial, .final, .initial, .final])
        XCTAssertEqual(Script.groups(of: "بابا").count, 2)
        XCTAssertEqual(tiles[0].shownGlyph, "ب\u{0640}")
    }

    func testTilesOfKhane() {
        // خ joins ا; ا breaks; ن joins ه.
        XCTAssertEqual(Script.tiles(of: "خانه").map(\.form), [.initial, .final, .initial, .final])
    }

    func testZeroWidthNonJoinerBreaksAGroup() {
        let tiles = Script.tiles(of: "می‌خواهم")
        XCTAssertEqual(tiles.count, 7)
        XCTAssertEqual(tiles[0].form, .initial) // م
        XCTAssertEqual(tiles[1].form, .final)   // ی before the non-joiner
        XCTAssertTrue(tiles[1].breakAfter)
        XCTAssertEqual(tiles[2].form, .initial) // خ
        // Swift joins ه and the non-joiner into one Character; the letters must still all be found.
        XCTAssertEqual(Script.letterChars(of: "راه‌اند"), ["ر", "ا", "ه", "ا", "ن", "د"])
    }

    func testVowelMarksAreIgnored() {
        XCTAssertEqual(Script.letterChars(of: "کِتاب"), ["ک", "ت", "ا", "ب"])
        XCTAssertEqual(Script.tiles(of: "مَن").count, 2)
    }

    func testPersianDigits() {
        XCTAssertEqual(Script.persianDigits(2026), "۲۰۲۶")
    }
}

final class CurriculumTests: XCTestCase {
    func testEveryLetterTaughtOnce() {
        let taught = Curriculum.allLetters
        XCTAssertEqual(taught.count, Script.letters.count)
        XCTAssertEqual(Set(taught), Set(Script.letters.map(\.char)))
    }

    func testFirstWordUsesOnlyFirstLetters() {
        XCTAssertTrue(Script.isReadable(Curriculum.firstWord.text, with: Set(Curriculum.firstLetters)))
        XCTAssertEqual(Array(Curriculum.units[0].letters.prefix(2)).sorted(), Curriculum.firstLetters.sorted())
    }

    func testWordsAndLinesUseOnlyKnownLetters() {
        for unit in Curriculum.units {
            let known = Curriculum.knownLetters(throughUnit: unit.id)
            for word in unit.words {
                XCTAssertTrue(Script.isReadable(word.text, with: known), "unit \(unit.id): \(word.text)")
            }
            XCTAssertTrue(Script.isReadable(unit.line.text, with: known), "unit \(unit.id) line")
        }
    }

    func testEveryWordLandsInASession() {
        for unit in Curriculum.units {
            let sessions = Curriculum.sessions(for: unit.id)
            XCTAssertEqual(sessions.count, 3)
            let introduced = Set(sessions[0].words.map(\.text) + sessions[1].words.map(\.text))
            XCTAssertEqual(introduced, Set(unit.words.map(\.text)), "unit \(unit.id)")
            XCTAssertFalse(sessions[0].words.isEmpty, "unit \(unit.id) session 1 has no word")
            XCTAssertFalse(sessions[1].words.isEmpty, "unit \(unit.id) session 2 has no word")
            XCTAssertNotNil(sessions[2].closingLine)
        }
    }

    func testReasonOrdersWordsButNotLetters() {
        let family = Curriculum.sessions(for: 5, reason: .family)
        let plain = Curriculum.sessions(for: 5)
        XCTAssertEqual(family.map(\.newLetters), plain.map(\.newLetters))
        XCTAssertTrue(family[2].words.first!.tags.contains(.family))
    }

    func testSpokenFormShownOnlyWhenReadable() {
        let nan = Curriculum.units[0].words.first { $0.text == "نان" }!
        XCTAssertNil(nan.spokenShown(knowing: Curriculum.knownLetters(throughUnit: 1)))
        XCTAssertEqual(nan.spokenShown(knowing: Curriculum.knownLetters(throughUnit: 2)), "نون")
    }

    func testEverythingHasAPronunciation() {
        for unit in Curriculum.units {
            for word in unit.words {
                XCTAssertNotNil(Pronunciation.of(word.text), word.text)
                if let spoken = word.spoken { XCTAssertNotNil(Pronunciation.of(spoken), spoken) }
            }
            XCTAssertNotNil(Pronunciation.of(unit.line.text), unit.line.text)
            if let spoken = unit.line.spoken { XCTAssertNotNil(Pronunciation.of(spoken), spoken) }
        }
    }

    func testShapeFamiliesUseRealLetters() {
        for family in Script.shapeFamilies {
            for char in family { XCTAssertNotNil(Script.letter(char), String(char)) }
        }
        XCTAssertEqual(Script.shapeFamily(of: "پ"), ["ب", "پ", "ت", "ث"])
        XCTAssertEqual(Script.shapeFamily(of: "م"), ["م"])
    }

    func testCoverageGrows() {
        let counts = Curriculum.units.map(\.readableWords)
        XCTAssertEqual(counts, counts.sorted())
        XCTAssertEqual(Curriculum.units.last?.textShare, 100)
    }

    func testVowelMarkLadder() {
        XCTAssertEqual(VowelMarks.policy(forUnit: 1), .always)
        XCTAssertEqual(VowelMarks.policy(forUnit: 3), .firstSight)
        XCTAssertEqual(VowelMarks.policy(forUnit: 6), .hintOnly)
    }
}

final class ReviewTests: XCTestCase {
    let start = Date(timeIntervalSince1970: 1_800_000_000)
    let cal = Calendar(identifier: .gregorian)

    func testIntervalsGrowAndCap() {
        var item = ReviewSchedule.newItem(id: "l:ب", kind: .letter, now: start, calendar: cal)
        XCTAssertEqual(item.due, cal.date(byAdding: .day, value: 1, to: start))
        var now = item.due
        var gaps: [Int] = []
        for _ in 0..<6 {
            item = ReviewSchedule.review(item, success: true, now: now, calendar: cal)
            gaps.append(cal.dateComponents([.day], from: now, to: item.due).day!)
            now = item.due
        }
        XCTAssertEqual(gaps, [3, 7, 16, 35, 35, 35])
    }

    func testMissStepsBackButNeverDeletes() {
        var item = ReviewSchedule.newItem(id: "w:نان", kind: .word, now: start, calendar: cal)
        item = ReviewSchedule.review(item, success: true, now: item.due, calendar: cal)
        item = ReviewSchedule.review(item, success: false, now: item.due, calendar: cal)
        XCTAssertEqual(item.stage, 0)
        XCTAssertEqual(item.id, "w:نان")
    }

    func testFade() {
        let item = ReviewSchedule.newItem(id: "l:م", kind: .letter, now: start, calendar: cal)
        XCTAssertEqual(ReviewSchedule.fade(of: item, now: start), 0)
        XCTAssertGreaterThan(ReviewSchedule.fade(of: item, now: item.due), 0)
        XCTAssertLessThanOrEqual(ReviewSchedule.fade(of: item, now: item.due.addingTimeInterval(90 * 86_400)), 1)
    }
}

final class ProgressTests: XCTestCase {
    func testWalkThroughFreeUnits() {
        var progress = LearnerProgress()
        progress.reason = .family
        var done = 0
        while let next = progress.nextSession(), Access.isOpen(next, hasPlus: false) {
            progress.complete(next, now: Date(timeIntervalSince1970: 1_800_000_000 + Double(done) * 86_400))
            done += 1
        }
        XCTAssertEqual(done, 6, "units 1 and 2, three sessions each")
        XCTAssertEqual(progress.finishedUnits, [1, 2])
        XCTAssertEqual(progress.learnedLetterCount, 8)
        XCTAssertEqual(progress.readableWords, 853)
        XCTAssertEqual(progress.nextSession()?.unit, 3)
        XCTAssertFalse(Access.isOpen(progress.nextSession()!, hasPlus: false))
        XCTAssertTrue(Access.isOpen(progress.nextSession()!, hasPlus: true))
        XCTAssertNotNil(progress.reviews["l:ب"])
        XCTAssertNotNil(progress.reviews["w:بابا"])
    }

    func testRoundTripAndOldFiles() throws {
        var progress = LearnerProgress()
        progress.name = "Sara"
        progress.complete(Curriculum.sessions(for: 1)[0], now: Date(timeIntervalSince1970: 1_800_000_000))
        let data = try JSONEncoder().encode(progress)
        XCTAssertEqual(try JSONDecoder().decode(LearnerProgress.self, from: data), progress)
        let old = try JSONDecoder().decode(LearnerProgress.self, from: Data("{\"name\":\"Ali\"}".utf8))
        XCTAssertEqual(old.name, "Ali")
        XCTAssertTrue(old.completedSessions.isEmpty)
    }

    func testWeekCountHasNoStreak() {
        var progress = LearnerProgress()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        progress.sessionDates = [now.addingTimeInterval(-86_400), now.addingTimeInterval(-10 * 86_400)]
        XCTAssertEqual(progress.sessionsThisWeek(now: now), 1)
    }
}

final class NowruzTests: XCTestCase {
    func testHaftSinStartsWithSin() {
        XCTAssertEqual(Nowruz.haftSin.count, 7)
        for word in Nowruz.haftSin {
            XCTAssertEqual(Script.letterChars(of: word.text).first, Nowruz.letter, word.text)
            XCTAssertNotNil(Pronunciation.of(word.text), word.text)
        }
        XCTAssertNotNil(Pronunciation.of(Nowruz.greeting.text))
        XCTAssertNotNil(Pronunciation.of(Nowruz.newYear.text))
    }

    func testSeason() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        func day(_ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: 2027, month: m, day: d, hour: 12))! }
        XCTAssertTrue(Nowruz.isSeason(day(3, 21), calendar: cal))
        XCTAssertTrue(Nowruz.isSeason(day(4, 2), calendar: cal))
        XCTAssertFalse(Nowruz.isSeason(day(3, 1), calendar: cal))
        XCTAssertFalse(Nowruz.isSeason(day(5, 1), calendar: cal))
    }
}

final class NameSpellingTests: XCTestCase {
    func testCommonNames() {
        XCTAssertEqual(NameSpelling.persian(for: "Sara"), "سارا")
        XCTAssertEqual(NameSpelling.persian(for: "Kerem"), "کرم")
        XCTAssertEqual(NameSpelling.persian(for: "Leila"), "لیلا")
        XCTAssertEqual(NameSpelling.persian(for: "Anna"), "آنا")
    }

    func testOutputIsPersianLettersOnly() {
        for name in ["Zoë", "Şirin", "Jean-Luc", "Max", "O'Brien"] {
            let spelled = NameSpelling.persian(for: name)
            XCTAssertFalse(spelled.isEmpty, name)
            XCTAssertTrue(spelled.allSatisfy { $0 == " " || Script.letter($0) != nil }, "\(name) → \(spelled)")
        }
    }
}
