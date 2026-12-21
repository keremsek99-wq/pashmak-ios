import Foundation

/// Content order is independent of elapsed days, saved timestamps and the weekly session goal.
private enum ReadingPath {
    static let courseIDs = Set(Curriculum.units.flatMap { unit in
        Curriculum.sessions(for: unit.id).map(\.id)
    })
    static let core = ReadingCatalog.all.filter { (1...3).contains($0.session) }

    /// Each extra needs one earlier text in the same set. No core text depends on an extra.
    static let extras: [(text: ReadingPassage, prerequisite: String)] = ReadingCatalog.all.compactMap { text in
        let previousSession: Int
        switch text.session {
        case 4, 5, 6: previousSession = text.session - 3
        case 7: previousSession = 6
        default: return nil
        }
        guard let previous = ReadingCatalog.all.first(where: {
            $0.set == text.set && $0.session == previousSession
        }) else { return nil }
        return (text, previous.id)
    }
}

public struct ReadingDraft: Codable, Equatable, Sendable {
    public let id: String
    public internal(set) var warmUpIDs: [String]
}

extension LearnerProgress {
    /// A restart must not turn four warm-ups into a fresh batch of four.
    public mutating func beginReading(_ reading: ReadingPassage, hasPlus: Bool, now: Date = Date()) -> [ReviewItem]? {
        guard canRead(reading, hasPlus: hasPlus) else { return nil }
        guard !finishedReadings.contains(reading.id) else { return [] }
        let warmUp: [ReviewItem]
        if let draft = readingDrafts.first(where: { $0.id == reading.id }) {
            let saved = reviews
            var seen = Set<String>()
            warmUp = draft.warmUpIDs.prefix(4).compactMap { key in
                guard seen.insert(key).inserted, let item = saved[key],
                      ReviewSchedule.isDue(item, now: now) else { return nil }
                return item
            }
        } else {
            warmUp = dueReviews(now: now, limit: 4)
        }
        readingDrafts.removeAll { $0.id == reading.id }
        readingDrafts.insert(ReadingDraft(id: reading.id, warmUpIDs: warmUp.map(\.id)), at: 0)
        return warmUp
    }

    public func isReadingInProgress(_ reading: ReadingPassage) -> Bool {
        readingDrafts.contains { $0.id == reading.id }
    }

    private var finishedBaseCourse: Bool {
        ReadingPath.courseIDs.isSubset(of: completedSessions)
    }

    /// The courtyard can preview the next title even when Plus is inactive.
    public var nextCoreReading: ReadingPassage? {
        guard finishedBaseCourse else { return nil }
        return ReadingPath.core.first { !finishedReadings.contains($0.id) }
    }

    /// Newest unlocked set first. Skipped readings from earlier sets remain available.
    public var availableExtras: [ReadingPassage] {
        guard finishedBaseCourse else { return [] }
        let finished = Set(finishedReadings)
        return ReadingPath.extras
            .filter { finished.contains($0.prerequisite) && !finished.contains($0.text.id) }
            .map { $0.text }
            .sorted { lhs, rhs in
                lhs.set == rhs.set ? lhs.session < rhs.session : lhs.set > rhs.set
            }
    }

    public var nextExtraReading: ReadingPassage? { suggestedExtra() }

    /// Only present known IDs once. Reading history survives a change of goal or subscription.
    public var pastReadings: [ReadingPassage] {
        guard finishedBaseCourse else { return [] }
        let finished = Set(finishedReadings)
        return ReadingCatalog.all.filter { finished.contains($0.id) }
    }

    public func canRead(_ reading: ReadingPassage, hasPlus: Bool) -> Bool {
        guard finishedBaseCourse, ReadingCatalog.passage(reading.id) == reading else { return false }
        if finishedReadings.contains(reading.id) { return true }
        return hasPlus && (nextCoreReading == reading || availableExtras.contains(reading))
    }

    /// Recheck access at the point of completion. Replays and double taps have no side effects.
    /// The base course's review schedule contains only its original letters and words.
    @discardableResult
    public mutating func finishReading(_ reading: ReadingPassage, hasPlus: Bool, now: Date = Date()) -> Bool {
        guard !finishedReadings.contains(reading.id), canRead(reading, hasPlus: hasPlus) else { return false }
        readingDrafts.removeAll { $0.id == reading.id }
        finishedReadings.append(reading.id)
        sessionDates.append(now)
        if sessionDates.count > 200 { sessionDates.removeFirst(sessionDates.count - 200) }
        return true
    }
}
