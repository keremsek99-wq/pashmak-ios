import Foundation

/// Everything the app remembers. It stays on the phone; there is no account and no server.
public struct LearnerProgress: Codable, Equatable, Sendable {
    public var onboardingDone = false
    public var reason: Reason?
    public var name: String = ""
    public var nameInPersian: String = ""
    public var completedSessions: [String] = []
    /// Stable catalog IDs, independent of alphabet progress and the review schedule.
    public var finishedReadings: [String] = []
    internal var listeningHistory: [String: ListeningAttempt] = [:]
    // Only a display preference for completed capstones. No score, date or typed answer.
    internal var detailReplayNext: Set<String> = []
    /// Open messages in most-recent-first order. A replay never replaces a draft.
    public internal(set) var readingDrafts: [ReadingDraft] = []
    public var readingDraft: ReadingDraft? { readingDrafts.first }
    public internal(set) var lessonDraft: LessonDraft?
    public var reviews: [String: ReviewItem] = [:]
    /// Confirmed misses only. Never infer a mistake from the stage of an old card.
    // The key marks a miss. The value picks a familiar example on the next turn.
    internal var practiceTurns: [String: Int] = [:]
    public var practiceIDs: Set<String> { Set(practiceTurns.keys) }
    public var sessionDates: [Date] = []
    public var remindersOn = false

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case onboardingDone, reason, name, nameInPersian, completedSessions, finishedReadings, listeningHistory, detailReplayNext, readingDrafts, lessonDraft, reviews, practiceTurns, sessionDates, remindersOn
    }

    private enum LegacyKeys: String, CodingKey { case readingDraft }

    /// Every field is optional on disk, so a file written by an older version still opens.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        onboardingDone = try c.decodeIfPresent(Bool.self, forKey: .onboardingDone) ?? false
        reason = try c.decodeIfPresent(Reason.self, forKey: .reason)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        nameInPersian = try c.decodeIfPresent(String.self, forKey: .nameInPersian) ?? ""
        completedSessions = try c.decodeIfPresent([String].self, forKey: .completedSessions) ?? []
        // A damaged optional reading field must never clear the base course.
        finishedReadings = (try? c.decode([String].self, forKey: .finishedReadings)) ?? []
        let details = (try? c.decode(Set<String>.self, forKey: .detailReplayNext)) ?? []
        let completed = Set(finishedReadings)
        detailReplayNext = Set(ReadingCatalog.all.compactMap { passage in
            guard details.contains(passage.id), completed.contains(passage.id),
                  ReadingReply.forPassage(passage) != nil else { return nil }
            return passage.id
        })
        if let drafts = try? c.decode([ReadingDraft].self, forKey: .readingDrafts) {
            readingDrafts = drafts
        } else if let legacy = try? decoder.container(keyedBy: LegacyKeys.self),
                  let old = try? legacy.decode(ReadingDraft.self, forKey: .readingDraft) {
            readingDrafts = [old]
        }
        lessonDraft = try? c.decode(LessonDraft.self, forKey: .lessonDraft)
        reviews = try c.decodeIfPresent([String: ReviewItem].self, forKey: .reviews) ?? [:]
        let heard = (try? c.decode([String: ListeningAttempt].self, forKey: .listeningHistory)) ?? [:]
        for (word, attempt) in heard where Listening.keys.contains(word) && reviews["w:" + word]?.kind == .word {
            listeningHistory[word] = attempt
        }
        let turns = (try? c.decode([String: Int].self, forKey: .practiceTurns)) ?? [:]
        for (id, turn) in turns where reviews[id] != nil && turn >= 0 {
            practiceTurns[id] = turn
        }
        sessionDates = try c.decodeIfPresent([Date].self, forKey: .sessionDates) ?? []
        remindersOn = try c.decodeIfPresent(Bool.self, forKey: .remindersOn) ?? false
    }

    public func isDone(_ session: SessionPlan) -> Bool { completedSessions.contains(session.id) }

    /// The first session not yet done, in course order.
    public func nextSession() -> SessionPlan? {
        for unit in Curriculum.units {
            for session in Curriculum.sessions(for: unit.id, reason: reason) where !isDone(session) {
                return session
            }
        }
        return nil
    }

    /// Units whose three sessions are all done.
    public var finishedUnits: [Int] {
        Curriculum.units.map(\.id).filter { id in
            Curriculum.sessions(for: id).allSatisfy { completedSessions.contains($0.id) }
        }
    }

    /// Letters met so far, in course order. A letter counts once its session is done.
    public var learnedLetters: [Character] {
        var result: [Character] = []
        for unit in Curriculum.units {
            for session in Curriculum.sessions(for: unit.id) where completedSessions.contains(session.id) {
                result.append(contentsOf: session.newLetters)
            }
        }
        return result
    }

    /// Letters set, out of 32. آ is not counted.
    public var learnedLetterCount: Int { learnedLetters.filter(Script.countsAsLetter).count }

    /// The headline counter: common words readable after the last finished unit.
    public var readableWords: Int {
        guard let last = finishedUnits.max(), let unit = Curriculum.units.first(where: { $0.id == last }) else { return 0 }
        return unit.readableWords
    }

    /// Sessions in the last seven days. The goal is three a week; nothing breaks below it.
    public func sessionsThisWeek(now: Date = Date()) -> Int {
        let start = now.addingTimeInterval(-7 * 86_400)
        return sessionDates.filter { $0 > start && $0 <= now }.count
    }

    /// Keep the original reading limits. In the closing session, give unfinished
    /// words the first slots, then fill the rest in the learner's preferred order.
    public func readingWords(for session: SessionPlan) -> [Word] {
        lessonWords(for: session)
    }

    /// Simulated sessions in previews and tests use the same list as the reader.
    public mutating func complete(_ session: SessionPlan, now: Date = Date()) {
        let answers = Dictionary(uniqueKeysWithValues: readingWords(for: session).map { ($0.text, true) })
        complete(session, readings: answers, now: now)
    }

    /// Only answered reading cards enter the schedule. "Not yet" is ready for
    /// the next warm-up or re-glaze without adding a step to the current lesson.
    public mutating func complete(_ session: SessionPlan, readings: [String: Bool], now: Date = Date()) {
        guard !isDone(session) else { return }
        let retryLetters = lessonDraft?.id == session.id ? lessonDraft?.retryLetterIDs : nil
        if lessonDraft?.id == session.id { lessonDraft = nil }
        completedSessions.append(session.id)
        sessionDates.append(now)
        if sessionDates.count > 200 { sessionDates.removeFirst(sessionDates.count - 200) }
        for letter in session.newLetters where reviews["l:\(letter)"] == nil {
            let id = "l:\(letter)"
            reviews[id] = ReviewSchedule.newItem(id: id, kind: .letter, now: now)
            if retryLetters?.contains(id) == true { practiceTurns[id] = 0 }
        }
        // An outside example is not another SRS success. Mark a miss due without
        // adding a new card, changing its stage or double-crediting the warm-up.
        if session.unit == 2, session.index == 2, readings["نان"] == false,
           var bread = reviews["w:نان"] {
            bread.due = min(bread.due, now)
            reviews[bread.id] = bread
            if practiceTurns[bread.id] == nil { practiceTurns[bread.id] = 0 }
        }
        for word in session.words {
            guard let gotIt = readings[word.text] else { continue }
            let id = "w:\(word.text)"
            var item = reviews[id] ?? ReviewSchedule.newItem(id: id, kind: .word, now: now)
            if !gotIt {
                item.due = min(item.due, now)
                if practiceTurns[id] == nil { practiceTurns[id] = 0 }
            }
            reviews[id] = item
        }
    }

    public mutating func record(reviewOf id: String, success: Bool, now: Date = Date()) {
        guard let item = reviews[id], ReviewSchedule.isDue(item, now: now) else { return }
        reviews[id] = ReviewSchedule.review(item, success: success, now: now)
        if success {
            practiceTurns.removeValue(forKey: id)
        } else if item.kind == .word, let turn = practiceTurns[id], turn < Int.max {
            // Only an actual graded miss advances the example, never a reveal or exit.
            practiceTurns[id] = turn + 1
        } else {
            practiceTurns[id] = 0
        }
        if item.kind == .word, let draft = lessonDraft {
            let text = String(id.dropFirst(2))
            if draft.answers[text] == false { lessonDraft?.reviewedAfterAnswer.insert(text) }
        }
        lessonDraft?.pendingWarmUpIDs.removeAll { $0 == id }
        for index in readingDrafts.indices {
            readingDrafts[index].warmUpIDs.removeAll { $0 == id }
        }
    }

    public func dueReviews(now: Date = Date(), limit: Int = 6) -> [ReviewItem] {
        ReviewSchedule.dueItems(Array(reviews.values), now: now, limit: limit, prioritizing: practiceIDs)
    }

    public func fade(ofLetter letter: Character, now: Date = Date()) -> Double {
        guard let item = reviews["l:\(letter)"] else { return 0 }
        return ReviewSchedule.fade(of: item, now: now)
    }
}

/// What is free and what needs Pashmak Plus.
public enum Access {
    /// Units 1 and 2 (eight letters, six sessions) are free.
    public static let freeUnits = 2

    public static var freeSessionCount: Int {
        Curriculum.units.filter { $0.id <= freeUnits }.reduce(0) {
            $0 + Curriculum.sessions(for: $1.id).count
        }
    }

    public static func isOpen(unit: Int, hasPlus: Bool) -> Bool {
        unit <= freeUnits || hasPlus
    }

    public static func isOpen(_ session: SessionPlan, hasPlus: Bool) -> Bool {
        isOpen(unit: session.unit, hasPlus: hasPlus)
    }
}

extension Reason {
    /// The learner's goal changes the priority of readable words, not the alphabet order.
    public var firstExampleUnit: Int? {
        Curriculum.units.first { unit in unit.words.contains { $0.tags.contains(self) } }?.id
    }
}
