import Foundation

/// Why the learner is here. It decides which example words come first, never which letters.
public enum Reason: String, Codable, CaseIterable, Sendable {
    case family, partner, travel, poetry
}

public struct Word: Identifiable, Hashable, Sendable {
    /// Written (standard) form.
    public let text: String
    /// Tehran colloquial form, only where it differs from the written one.
    public let spoken: String?
    /// Written form with short-vowel marks, for the early units.
    public let vocalized: String?
    public let meaning: String
    public let meaningTR: String
    /// The related Turkish word, shown only in the Turkish interface ("kitap" for کتاب).
    public let turkish: String?
    public let tags: Set<Reason>

    public var id: String { text }

    /// The colloquial form to print next to the written one. Nil when there is none or when it uses a letter
    /// not taught yet (نون in unit 1 needs و); the audio still plays the colloquial form.
    public func spokenShown(knowing known: Set<Character>) -> String? {
        guard let spoken, Script.isReadable(spoken, with: known) else { return nil }
        return spoken
    }

    public init(_ text: String, _ meaning: String, tr meaningTR: String, spoken: String? = nil, vocalized: String? = nil, turkish: String? = nil, tags: Set<Reason> = []) {
        self.text = text
        self.spoken = spoken
        self.vocalized = vocalized
        self.meaning = meaning
        self.meaningTR = meaningTR
        self.turkish = turkish
        self.tags = tags
    }
}

/// The real sentence that closes a unit, written only with letters the learner knows by then.
public struct Line: Hashable, Sendable {
    public let text: String
    public let spoken: String?
    public let meaning: String
    public let meaningTR: String
    public let source: String?

    public init(_ text: String, _ meaning: String, tr meaningTR: String, spoken: String? = nil, source: String? = nil) {
        self.text = text
        self.spoken = spoken
        self.meaning = meaning
        self.meaningTR = meaningTR
        self.source = source
    }
}

public struct CourseUnit: Identifiable, Hashable, Sendable {
    public let id: Int
    public let letters: [Character]
    public let words: [Word]
    public let line: Line
    /// Common words readable once the unit is done (wordfreq Persian list, top 20,000; see README).
    public let readableWords: Int
    /// Share of running text those words make up, in percent.
    public let textShare: Double
}

/// One sitting of three to five minutes. Each unit has three: two that bring two new letters each, then one that joins and reads.
public struct SessionPlan: Identifiable, Hashable, Sendable {
    public let unit: Int
    public let index: Int
    public let newLetters: [Character]
    public let words: [Word]
    public let closingLine: Line?

    public var id: String { "u\(unit)s\(index)" }
}

/// How short-vowel marks are shown: all the time early on, then on first sight, then only as a hint.
public enum VowelMarks: Sendable {
    case always, firstSight, hintOnly

    public static func policy(forUnit unit: Int) -> VowelMarks {
        switch unit {
        case ...2: return .always
        case 3...4: return .firstSight
        default: return .hintOnly
        }
    }
}

public enum Curriculum {
    /// The two letters and the word of the onboarding: the first real word in under a minute.
    public static let firstLetters: [Character] = ["ب", "ا"]
    public static let firstWord = Word("بابا", "dad", tr: "baba", turkish: "baba", tags: [.family])

    public static let units: [CourseUnit] = [
        CourseUnit(
            id: 1, letters: ["ا", "ب", "م", "ن"],
            words: [
                Word("بابا", "dad", tr: "baba", turkish: "baba", tags: [.family]),
                Word("با", "with", tr: "ile"),
                Word("مامان", "mom", tr: "anne", tags: [.family]),
                Word("نان", "bread", tr: "ekmek", spoken: "نون", tags: [.travel]),
                Word("نام", "name", tr: "ad", turkish: "nam"),
                Word("من", "I, me", tr: "ben", vocalized: "مَن"),
                Word("ما", "we", tr: "biz", tags: [.partner]),
                Word("بام", "roof", tr: "dam")
            ],
            line: Line("بابا با مامان", "Dad, with Mom", tr: "Babam, annemle"),
            readableWords: 49, textShare: 3.3
        ),
        CourseUnit(
            id: 2, letters: ["د", "ر", "و", "ه"],
            words: [
                Word("مادر", "mother", tr: "anne", vocalized: "مادَر", tags: [.family]),
                Word("برادر", "brother", tr: "erkek kardeş", vocalized: "بَرادَر", tags: [.family]),
                Word("در", "door; in", tr: "kapı; içinde", vocalized: "دَر"),
                Word("مرد", "man", tr: "adam", vocalized: "مَرد", turkish: "mert"),
                Word("بادام", "almond", tr: "badem", turkish: "badem", tags: [.travel]),
                Word("ماه", "moon; month", tr: "ay", tags: [.poetry]),
                Word("نه", "no", tr: "hayır", vocalized: "نَه"),
                Word("دو", "two", tr: "iki"),
                Word("او", "he, she", tr: "o"),
                Word("راه", "road, way", tr: "yol", tags: [.travel]),
                Word("نامه", "letter (mail)", tr: "mektup", vocalized: "نامِه", turkish: "name"),
                Word("هنر", "art", tr: "sanat", vocalized: "هُنَر", turkish: "hüner", tags: [.poetry])
            ],
            line: Line("مادر و بابا در راه‌اند.", "Mom and Dad are on the way.", tr: "Annem ve babam yolda."),
            readableWords: 853, textShare: 20.5
        ),
        CourseUnit(
            id: 3, letters: ["ی", "ک", "ت", "ش"],
            words: [
                Word("ایران", "Iran", tr: "İran", turkish: "İran"),
                Word("کار", "work", tr: "iş"),
                Word("یک", "one", tr: "bir", vocalized: "یِک"),
                Word("بیمار", "sick", tr: "hasta"),
                Word("کتاب", "book", tr: "kitap", vocalized: "کِتاب", turkish: "kitap"),
                Word("شب", "night", tr: "gece", vocalized: "شَب", tags: [.poetry]),
                Word("تو", "you", tr: "sen", tags: [.partner]),
                Word("شیر", "milk; lion", tr: "süt; aslan"),
                Word("شیرین", "sweet", tr: "tatlı", turkish: "şirin", tags: [.partner]),
                Word("تاریک", "dark", tr: "karanlık"),
                Word("شما", "you (plural, polite)", tr: "siz", vocalized: "شُما")
            ],
            line: Line("تو کتاب داری؟", "Do you have a book?", tr: "Kitabın var mı?"),
            readableWords: 4242, textShare: 46.1
        ),
        CourseUnit(
            id: 4, letters: ["آ", "س", "ل", "ز"],
            words: [
                Word("آب", "water", tr: "su", tags: [.travel]),
                Word("سیب", "apple", tr: "elma", tags: [.travel]),
                Word("سال", "year", tr: "yıl"),
                Word("است", "is", tr: "-dir", spoken: "ـه", vocalized: "اَست"),
                Word("آسمان", "sky", tr: "gök", spoken: "آسمون", vocalized: "آسِمان", tags: [.poetry]),
                Word("دوست", "friend", tr: "arkadaş", turkish: "dost", tags: [.partner]),
                Word("سلام", "hello", tr: "merhaba", vocalized: "سَلام", turkish: "selam"),
                Word("دل", "heart", tr: "gönül", vocalized: "دِل", tags: [.partner, .poetry]),
                Word("زن", "woman; wife", tr: "kadın; eş", vocalized: "زَن"),
                Word("زبان", "language; tongue", tr: "dil", vocalized: "زَبان"),
                Word("بازار", "market", tr: "pazar", turkish: "pazar", tags: [.travel]),
                Word("زمستان", "winter", tr: "kış", spoken: "زمستون", vocalized: "زِمِستان"),
                Word("روز", "day", tr: "gün")
            ],
            line: Line("سلام، دوستِ من!", "Hello, my friend!", tr: "Merhaba dostum!"),
            readableWords: 8000, textShare: 64.6
        ),
        CourseUnit(
            id: 5, letters: ["خ", "گ", "پ", "ف"],
            words: [
                Word("خانه", "home, house", tr: "ev", spoken: "خونه", turkish: "hane", tags: [.family]),
                Word("خوب", "good", tr: "iyi"),
                Word("خواهر", "sister", tr: "kız kardeş", tags: [.family]),
                Word("دختر", "daughter; girl", tr: "kız", vocalized: "دُختَر", tags: [.family]),
                Word("خاله", "aunt (mother's sister)", tr: "teyze", tags: [.family]),
                Word("گل", "flower", tr: "çiçek", vocalized: "گُل", turkish: "gül", tags: [.poetry, .partner]),
                Word("خیلی", "very", tr: "çok"),
                Word("می‌خواهم", "I want", tr: "istiyorum", spoken: "می‌خوام"),
                Word("پدر", "father", tr: "baba", vocalized: "پِدَر", tags: [.family]),
                Word("پسر", "son; boy", tr: "oğlan", vocalized: "پِسَر", tags: [.family]),
                Word("فارسی", "Persian (language)", tr: "Farsça", turkish: "Farsi"),
                Word("پنیر", "cheese", tr: "peynir", turkish: "peynir", tags: [.travel]),
                Word("برف", "snow", tr: "kar", vocalized: "بَرف"),
                Word("پدربزرگ", "grandfather", tr: "dede", tags: [.family])
            ],
            line: Line("پدر و مادرم در خانه‌اند.", "My father and mother are at home.", tr: "Babam ve annem evde."),
            readableWords: 11988, textShare: 78.3
        ),
        CourseUnit(
            id: 6, letters: ["ج", "چ", "ق", "ع"],
            words: [
                Word("چای", "tea", tr: "çay", turkish: "çay", tags: [.travel]),
                Word("جان", "dear; soul", tr: "can", spoken: "جون", turkish: "can", tags: [.family, .partner]),
                Word("چشم", "eye", tr: "göz"),
                Word("چرا", "why", tr: "neden"),
                Word("چه", "what", tr: "ne"),
                Word("جوان", "young", tr: "genç", spoken: "جوون"),
                Word("عمو", "uncle (father's brother)", tr: "amca", tags: [.family]),
                Word("عمه", "aunt (father's sister)", tr: "hala", tags: [.family]),
                Word("عشق", "love", tr: "aşk", turkish: "aşk", tags: [.partner, .poetry]),
                Word("قلب", "heart", tr: "kalp", turkish: "kalp", tags: [.partner]),
                Word("قند", "sugar cube", tr: "kesme şeker", tags: [.travel]),
                Word("جمعه", "Friday", tr: "cuma", turkish: "cuma")
            ],
            line: Line("مامان جان، چای می‌خواهی؟", "Mom dear, would you like tea?", tr: "Anneciğim, çay ister misin?", spoken: "مامان جون، چای می‌خوای؟"),
            readableWords: 14925, textShare: 90.1
        ),
        CourseUnit(
            id: 7, letters: ["ح", "ط", "ص", "غ"],
            words: [
                Word("حال", "how one is; state", tr: "hal", turkish: "hal"),
                Word("حالا", "now", tr: "şimdi"),
                Word("طلا", "gold", tr: "altın"),
                Word("حرف", "letter; word", tr: "harf; söz", turkish: "harf"),
                Word("طبیعت", "nature", tr: "doğa", turkish: "tabiat", tags: [.travel, .poetry]),
                Word("صبح", "morning", tr: "sabah", turkish: "sabah"),
                Word("باغ", "garden", tr: "bahçe", turkish: "bağ", tags: [.poetry, .travel]),
                Word("مرغ", "chicken; bird", tr: "tavuk; kuş", tags: [.travel]),
                Word("صدا", "voice; sound", tr: "ses", turkish: "seda"),
                Word("صبر", "patience", tr: "sabır", turkish: "sabır", tags: [.poetry]),
                Word("غم", "sorrow", tr: "keder", turkish: "gam", tags: [.poetry])
            ],
            line: Line("صبح بخیر! حالت چطور است؟", "Good morning! How are you?", tr: "Günaydın! Nasılsın?", spoken: "صبح بخیر! حالت چطوره؟"),
            readableWords: 16864, textShare: 97.2
        ),
        CourseUnit(
            id: 8, letters: ["ذ", "ض", "ظ", "ث", "ژ"],
            words: [
                Word("غذا", "food", tr: "yemek", turkish: "gıda", tags: [.travel]),
                Word("ضعیف", "weak", tr: "zayıf", turkish: "zayıf"),
                Word("حاضر", "ready", tr: "hazır", turkish: "hazır"),
                Word("ذرت", "corn", tr: "mısır"),
                Word("ظهر", "noon", tr: "öğle"),
                Word("مثل", "like, as", tr: "gibi", turkish: "misal"),
                Word("نظر", "opinion; glance", tr: "görüş; bakış", turkish: "nazar"),
                Word("ثانیه", "second (time)", tr: "saniye", turkish: "saniye"),
                Word("ژاله", "dew", tr: "çiy", tags: [.poetry]),
                Word("مژه", "eyelash", tr: "kirpik", tags: [.partner])
            ],
            line: Line("بنی‌آدم اعضای یک پیکرند", "Human beings are members of one body", tr: "İnsanoğlu bir bedenin uzuvlarıdır", source: "Saadi, Golestan"),
            readableWords: 17787, textShare: 100
        )
    ]

    public static var allLetters: [Character] { units.flatMap(\.letters) }

    /// Letters known after a unit is finished.
    public static func knownLetters(throughUnit unit: Int) -> Set<Character> {
        Set(units.filter { $0.id <= unit }.flatMap(\.letters))
    }

    /// The three sessions of a unit. Words go to the first session in which all their letters are known.
    public static func sessions(for unitID: Int, reason: Reason? = nil) -> [SessionPlan] {
        guard let unit = units.first(where: { $0.id == unitID }) else { return [] }
        let before = knownLetters(throughUnit: unitID - 1)
        let split = min(2, unit.letters.count)
        let firstNew = Array(unit.letters.prefix(split))
        let secondNew = Array(unit.letters.dropFirst(split))
        let afterFirst = before.union(firstNew)
        let afterSecond = afterFirst.union(secondNew)
        let ordered = order(unit.words, for: reason)
        let firstWords = ordered.filter { Script.isReadable($0.text, with: afterFirst) }
        let secondWords = ordered.filter { Script.isReadable($0.text, with: afterSecond) && !Script.isReadable($0.text, with: afterFirst) }
        return [
            SessionPlan(unit: unitID, index: 0, newLetters: firstNew, words: firstWords, closingLine: nil),
            SessionPlan(unit: unitID, index: 1, newLetters: secondNew, words: secondWords, closingLine: nil),
            SessionPlan(unit: unitID, index: 2, newLetters: [], words: ordered, closingLine: unit.line)
        ]
    }

    /// Words tagged with the learner's reason come first; the rest keep their written order.
    public static func order(_ words: [Word], for reason: Reason?) -> [Word] {
        guard let reason else { return words }
        let tagged = words.filter { $0.tags.contains(reason) }
        let rest = words.filter { !$0.tags.contains(reason) }
        return tagged + rest
    }

    public static func unit(containing letter: Character) -> Int? {
        units.first(where: { $0.letters.contains(letter) })?.id
    }
}
