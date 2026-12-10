import Foundation

/// One letter of the Persian alphabet. آ is kept as its own entry because learners meet it as a separate shape.
public struct Letter: Identifiable, Hashable, Sendable {
    public let char: Character
    /// Latin name used in the interface ("be", "pe").
    public let name: String
    /// Letter name written in Persian, used for the audio clip.
    public let spokenName: String
    /// The sound the letter usually stands for, as a short Latin hint.
    public let sound: String
    /// Persian-only letters are not used in Arabic: پ چ ژ گ.
    public let persianOnly: Bool
    /// Another letter with the same sound in modern Persian, if any (ط sounds like ت).
    public let soundsLike: Character?

    public var id: String { String(char) }

    /// False for the eight letters that never join the letter after them (on their left).
    public var joinsNext: Bool { !Script.nonJoining.contains(char) }

    public init(_ char: Character, name: String, spokenName: String, sound: String, persianOnly: Bool = false, soundsLike: Character? = nil) {
        self.char = char
        self.name = name
        self.spokenName = spokenName
        self.sound = sound
        self.persianOnly = persianOnly
        self.soundsLike = soundsLike
    }
}

/// Where a letter sits in a connected group, which decides its shape.
public enum LetterForm: String, CaseIterable, Sendable {
    case isolated, initial, medial, final

    public var label: String {
        switch self {
        case .isolated: return "Alone"
        case .initial: return "Start"
        case .medial: return "Middle"
        case .final: return "End"
        }
    }
}

/// One letter inside a word, with the joins on each side. Persian runs right to left, so
/// `joinsPrevious` is the joint on the letter's right edge and `joinsNext` the joint on its left edge.
public struct WordTile: Hashable, Sendable {
    public let char: Character
    public let joinsPrevious: Bool
    public let joinsNext: Bool
    /// True where a zero-width non-joiner or a space separates this tile from the next one.
    public let breakAfter: Bool

    public var form: LetterForm {
        switch (joinsPrevious, joinsNext) {
        case (false, false): return .isolated
        case (false, true): return .initial
        case (true, true): return .medial
        case (true, false): return .final
        }
    }

    /// The glyph as it looks in this position, shown on its own with a tatweel standing in for the joint.
    public var shownGlyph: String { Script.glyph(char, form: form) }
}

public enum Script {
    public static let tatweel: Character = "\u{0640}"
    public static let zwnj: Character = "\u{200C}"

    /// Letters that never join the following letter.
    public static let nonJoining: Set<Character> = ["ا", "آ", "د", "ذ", "ر", "ز", "ژ", "و"]

    public static let letters: [Letter] = [
        Letter("ا", name: "alef", spokenName: "الف", sound: "a"),
        Letter("آ", name: "alef with madda", spokenName: "آ", sound: "aa"),
        Letter("ب", name: "be", spokenName: "بِ", sound: "b"),
        Letter("پ", name: "pe", spokenName: "پِ", sound: "p", persianOnly: true),
        Letter("ت", name: "te", spokenName: "تِ", sound: "t"),
        Letter("ث", name: "se", spokenName: "ثِ", sound: "s", soundsLike: "س"),
        Letter("ج", name: "jim", spokenName: "جیم", sound: "j"),
        Letter("چ", name: "che", spokenName: "چِ", sound: "ch", persianOnly: true),
        Letter("ح", name: "he", spokenName: "حِ", sound: "h", soundsLike: "ه"),
        Letter("خ", name: "khe", spokenName: "خِ", sound: "kh"),
        Letter("د", name: "dal", spokenName: "دال", sound: "d"),
        Letter("ذ", name: "zal", spokenName: "ذال", sound: "z", soundsLike: "ز"),
        Letter("ر", name: "re", spokenName: "رِ", sound: "r"),
        Letter("ز", name: "ze", spokenName: "زِ", sound: "z"),
        Letter("ژ", name: "zhe", spokenName: "ژِ", sound: "zh", persianOnly: true),
        Letter("س", name: "sin", spokenName: "سین", sound: "s"),
        Letter("ش", name: "shin", spokenName: "شین", sound: "sh"),
        Letter("ص", name: "sad", spokenName: "صاد", sound: "s", soundsLike: "س"),
        Letter("ض", name: "zad", spokenName: "ضاد", sound: "z", soundsLike: "ز"),
        Letter("ط", name: "ta", spokenName: "طا", sound: "t", soundsLike: "ت"),
        Letter("ظ", name: "za", spokenName: "ظا", sound: "z", soundsLike: "ز"),
        Letter("ع", name: "eyn", spokenName: "عین", sound: "'"),
        Letter("غ", name: "gheyn", spokenName: "غین", sound: "gh", soundsLike: "ق"),
        Letter("ف", name: "fe", spokenName: "فِ", sound: "f"),
        Letter("ق", name: "ghaf", spokenName: "قاف", sound: "gh"),
        Letter("ک", name: "kaf", spokenName: "کاف", sound: "k"),
        Letter("گ", name: "gaf", spokenName: "گاف", sound: "g", persianOnly: true),
        Letter("ل", name: "lam", spokenName: "لام", sound: "l"),
        Letter("م", name: "mim", spokenName: "میم", sound: "m"),
        Letter("ن", name: "nun", spokenName: "نون", sound: "n"),
        Letter("و", name: "vav", spokenName: "واو", sound: "v · u · o"),
        Letter("ه", name: "he", spokenName: "هِ", sound: "h · e"),
        Letter("ی", name: "ye", spokenName: "یِ", sound: "y · i")
    ]

    private static let byChar: [Character: Letter] = Dictionary(uniqueKeysWithValues: letters.map { ($0.char, $0) })

    public static func letter(_ char: Character) -> Letter? { byChar[char] }

    /// The alphabet has 32 letters; آ is alef with a madda, taught as its own shape but not counted.
    public static let alphabetSize = 32

    public static func countsAsLetter(_ char: Character) -> Bool { char != "آ" }

    /// Short-vowel marks and other diacritics. They never change how letters join.
    public static func isMark(_ char: Character) -> Bool {
        char.unicodeScalars.allSatisfy { (0x064B...0x065F).contains($0.value) || $0.value == 0x0670 }
    }

    /// The word's code points as single characters. Swift groups a letter with its vowel mark (کِ) and with a
    /// following zero-width non-joiner (ی‌) into one Character, so the script is always walked scalar by scalar.
    static func scalars(of word: String) -> [Character] {
        word.unicodeScalars.map(Character.init)
    }

    /// Persian letters of a word in reading order, without marks, spaces or joiners.
    public static func letterChars(of word: String) -> [Character] {
        scalars(of: word).filter { byChar[$0] != nil }
    }

    /// Splits a word into tiles with their joins. A non-joining letter, a zero-width non-joiner and a space all end a connected group.
    public static func tiles(of word: String) -> [WordTile] {
        var chars: [Character] = []
        var breaks: [Bool] = []
        for ch in scalars(of: word) {
            if isMark(ch) { continue }
            if ch == zwnj || ch == " " {
                if !breaks.isEmpty { breaks[breaks.count - 1] = true }
                continue
            }
            guard byChar[ch] != nil else { continue }
            chars.append(ch)
            breaks.append(false)
        }
        var result: [WordTile] = []
        for i in chars.indices {
            let previousJoins = i > 0 && !breaks[i - 1] && !nonJoining.contains(chars[i - 1])
            let nextJoins = i < chars.count - 1 && !breaks[i] && !nonJoining.contains(chars[i])
            result.append(WordTile(char: chars[i], joinsPrevious: previousJoins, joinsNext: nextJoins, breakAfter: breaks[i]))
        }
        return result
    }

    /// Connected groups of a word: بابا gives [با, با].
    public static func groups(of word: String) -> [[WordTile]] {
        var groups: [[WordTile]] = []
        var current: [WordTile] = []
        for tile in tiles(of: word) {
            current.append(tile)
            if !tile.joinsNext {
                groups.append(current)
                current = []
            }
        }
        if !current.isEmpty { groups.append(current) }
        return groups
    }

    /// The forms a learner should see for a letter: four for joining letters, two for the eight that never join the next letter.
    public static func forms(of char: Character) -> [LetterForm] {
        nonJoining.contains(char) ? [.isolated, .final] : LetterForm.allCases
    }

    /// A positional form shown alone. The tatweel draws the joint so the shape reads as connected.
    public static func glyph(_ char: Character, form: LetterForm) -> String {
        let t = String(tatweel)
        let c = String(char)
        switch form {
        case .isolated: return c
        case .initial: return nonJoining.contains(char) ? c : c + t
        case .medial: return nonJoining.contains(char) ? t + c : t + c + t
        case .final: return t + c
        }
    }

    /// True when every letter of the word is in the known set.
    public static func isReadable(_ word: String, with known: Set<Character>) -> Bool {
        let chars = letterChars(of: word)
        return !chars.isEmpty && chars.allSatisfy { known.contains($0) }
    }

    /// Persian digits for content; the interface keeps the user's own digits.
    public static func persianDigits(_ number: Int) -> String {
        let digits: [Character] = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
        return String(String(number).map { ch in ch.wholeNumberValue.map { digits[$0] } ?? ch })
    }
}
