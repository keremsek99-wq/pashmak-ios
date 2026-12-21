import Foundation

/// A listening attempt belongs only to this optional exercise. A choice is saved
/// once, before feedback. There is no recording, speech recognition or typed input.
struct ListeningAttempt: Codable, Equatable, Sendable {
    let date: Date
    let correct: Bool
    // Latest first choice at least seven days after a correct listening answer.
    let delayed: Bool?

    var nextDate: Date { date.addingTimeInterval(correct ? 604_800 : 86_400) }
}

public struct ListeningCard: Equatable, Sendable {
    public let target: Word
    public let options: [Word]
    fileprivate let previous: ListeningAttempt?
}

public enum Listening {
    /// Contrasts with distinct meanings in both interface languages.
    static let pairs: [(String, String)] = [
        ("یک", "دو"),
        ("سیب", "بادام"),
        ("نان", "پنیر"),
        ("چای", "آب"),
        ("مرغ", "ذرت"),
        ("قند", "غذا"),
        ("باغ", "بازار"),
        ("خانه", "راه"),
        ("بابا", "مامان"),
        ("خواهر", "برادر"),
        ("خاله", "عمه"),
        ("عمو", "پدربزرگ"),
        ("پسر", "دختر"),
        ("من", "ما"),
        ("تو", "شما"),
        ("چه", "چرا"),
        ("روز", "شب"),
        ("صبح", "ظهر"),
        ("ماه", "سال"),
        ("زمستان", "برف"),
        ("کتاب", "نامه"),
        ("کار", "هنر"),
        ("گل", "طلا"),
        ("چشم", "مژه"),
    ]

    static let words = Dictionary(uniqueKeysWithValues: Curriculum.units.flatMap(\.words).map { ($0.text, $0) })
    static let keys = Set(pairs.flatMap { [$0.0, $0.1] })
    public static let roundLimit = 4
}

public extension LearnerProgress {
    /// Each word contributes at most one result, even across months of practice.
    var delayedListening: (correct: Int, total: Int) {
        let results = listeningHistory.values.compactMap(\.delayed)
        return (results.filter { $0 }.count, results.count)
    }

    func canListen(hasClip: (String) -> Bool) -> Bool {
        guard !pastReadings.isEmpty else { return false }
        return Listening.pairs.contains { left, right in
            reviews["w:" + left]?.kind == .word && reviews["w:" + right]?.kind == .word
                && hasClip(left) && hasClip(right)
        }
    }

    /// Available in the reading archive. Historic readings stay available after Plus expires.
    /// No preview, fresh lesson or warm-up is affected. Draw at most one target from a pair.
    func listeningRound(now: Date = Date(), hasClip: (String) -> Bool) -> [ListeningCard] {
        guard !pastReadings.isEmpty else { return [] }
        let recent = finishedReadings.reversed().prefix(7).compactMap(ReadingCatalog.passage)
        let familiar = recent.reduce(into: Set<String>()) { $0.formUnion(PracticeContext.words(in: $1.text)) }
        var due: [ListeningCard] = []
        var fresh: [ListeningCard] = []
        for (left, right) in Listening.pairs {
            guard let a = Listening.words[left], let b = Listening.words[right],
                  reviews["w:" + left]?.kind == .word, reviews["w:" + right]?.kind == .word,
                  hasClip(left), hasClip(right) else { continue }
            for word in [a, b] {
                let last = listeningHistory[word.text]
                if let last, now < last.nextDate { continue }
                let card = ListeningCard(target: word, options: [a, b].shuffled(), previous: last)
                if last == nil { fresh.append(card) } else { due.append(card) }
            }
        }
        // Let at least one unseen word through in a full round when available.
        due.shuffle()
        due.sort { ($0.previous?.nextDate ?? now) < ($1.previous?.nextDate ?? now) }
        fresh.shuffle()
        let related = fresh.filter { familiar.contains($0.target.text) }
        let other = fresh.filter { !familiar.contains($0.target.text) }
        let priority = Listening.roundLimit - 1
        let queue = Array(due.prefix(priority)) + related + other + Array(due.dropFirst(priority))
        var seen = Set<String>()
        var result: [ListeningCard] = []
        for card in queue where !seen.contains(card.target.text) {
            seen.formUnion(card.options.map(\.text))
            result.append(card)
            if result.count == Listening.roundLimit { break }
        }
        return result.shuffled()
    }

    /// An open card is a snapshot. A double tap, stale callback or rolled-back
    /// clock cannot replace an answer or change the normal word-review schedule.
    @discardableResult
    mutating func answerListening(_ card: ListeningCard, choice: Word, now: Date = Date()) -> Bool {
        let key = card.target.text
        guard !pastReadings.isEmpty, card.options.contains(choice),
              listeningHistory[key] == card.previous,
              card.options.allSatisfy({ reviews["w:" + $0.text]?.kind == .word }) else { return false }
        if let last = card.previous, now < last.nextDate { return false }
        let correct = card.target == choice
        let measured = card.previous?.correct == true ? correct : card.previous?.delayed
        listeningHistory[key] = ListeningAttempt(date: now, correct: correct, delayed: measured)
        return true
    }

    /// Give meaning in context only after a choice, using completed material.
    func listeningExample(for word: Word) -> PracticePhrase? {
        for key in finishedReadings.reversed() {
            if let reading = ReadingCatalog.passage(key), PracticeContext.contains(word.text, in: reading) {
                return PracticePhrase(reading.text, reading.latin, reading.meaning, reading.meaningTR)
            }
        }
        return PracticeContext.examples(word.text, learned: reviews, letters: Set(learnedLetters)).first
    }
}
