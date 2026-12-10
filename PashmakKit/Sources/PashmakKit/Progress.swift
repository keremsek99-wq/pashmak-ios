import Foundation

/// Everything the app remembers. It stays on the phone; there is no account and no server.
public struct LearnerProgress: Codable, Equatable, Sendable {
    public var onboardingDone = false
    public var reason: Reason?
    public var name: String = ""
    public var nameInPersian: String = ""
    public var completedSessions: [String] = []
    public var reviews: [String: ReviewItem] = [:]
    public var sessionDates: [Date] = []
    public var remindersOn = false

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case onboardingDone, reason, name, nameInPersian, completedSessions, reviews, sessionDates, remindersOn
    }

    /// Every field is optional on disk, so a file written by an older version still opens.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        onboardingDone = try c.decodeIfPresent(Bool.self, forKey: .onboardingDone) ?? false
        reason = try c.decodeIfPresent(Reason.self, forKey: .reason)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        nameInPersian = try c.decodeIfPresent(String.self, forKey: .nameInPersian) ?? ""
        completedSessions = try c.decodeIfPresent([String].self, forKey: .completedSessions) ?? []
        reviews = try c.decodeIfPresent([String: ReviewItem].self, forKey: .reviews) ?? [:]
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

    /// Marks a session done and schedules its new letters and words for review.
    public mutating func complete(_ session: SessionPlan, now: Date = Date()) {
        if !completedSessions.contains(session.id) { completedSessions.append(session.id) }
        sessionDates.append(now)
        if sessionDates.count > 200 { sessionDates.removeFirst(sessionDates.count - 200) }
        for letter in session.newLetters where reviews["l:\(letter)"] == nil {
            reviews["l:\(letter)"] = ReviewSchedule.newItem(id: "l:\(letter)", kind: .letter, now: now)
        }
        for word in session.words where reviews["w:\(word.text)"] == nil {
            reviews["w:\(word.text)"] = ReviewSchedule.newItem(id: "w:\(word.text)", kind: .word, now: now)
        }
    }

    public mutating func record(reviewOf id: String, success: Bool, now: Date = Date()) {
        guard let item = reviews[id] else { return }
        reviews[id] = ReviewSchedule.review(item, success: success, now: now)
    }

    public func dueReviews(now: Date = Date(), limit: Int = 6) -> [ReviewItem] {
        ReviewSchedule.dueItems(Array(reviews.values), now: now, limit: limit)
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

    public static func isOpen(unit: Int, hasPlus: Bool) -> Bool {
        unit <= freeUnits || hasPlus
    }

    public static func isOpen(_ session: SessionPlan, hasPlus: Bool) -> Bool {
        isOpen(unit: session.unit, hasPlus: hasPlus)
    }
}
