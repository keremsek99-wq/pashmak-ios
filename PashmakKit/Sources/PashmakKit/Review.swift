import Foundation

/// A learned letter or word coming back for review ("re-glazing" a tile).
public struct ReviewItem: Codable, Hashable, Sendable, Identifiable {
    public enum Kind: String, Codable, Sendable { case letter, word }

    public let id: String
    public let kind: Kind
    /// 0 before the first successful review; grows by one with each success.
    public var stage: Int
    public var due: Date
    public var lastReviewed: Date

    public init(id: String, kind: Kind, stage: Int = 0, due: Date, lastReviewed: Date) {
        self.id = id
        self.kind = kind
        self.stage = stage
        self.due = due
        self.lastReviewed = lastReviewed
    }
}

/// Expanding intervals of 1, 3, 7, 16 and 35 days. A miss shortens the next wait; nothing is ever deleted.
public enum ReviewSchedule {
    public static let intervalsInDays = [1, 3, 7, 16, 35]

    static func days(forStage stage: Int) -> Int {
        let index = max(0, min(stage, intervalsInDays.count - 1))
        return intervalsInDays[index]
    }

    /// A newly learned item is first due one day later.
    public static func newItem(id: String, kind: ReviewItem.Kind, now: Date = Date(), calendar: Calendar = .current) -> ReviewItem {
        ReviewItem(id: id, kind: kind, stage: 0, due: add(days: days(forStage: 0), to: now, calendar: calendar), lastReviewed: now)
    }

    public static func review(_ item: ReviewItem, success: Bool, now: Date = Date(), calendar: Calendar = .current) -> ReviewItem {
        var next = item
        next.lastReviewed = now
        if success {
            next.stage = min(item.stage + 1, intervalsInDays.count - 1)
            next.due = add(days: days(forStage: next.stage), to: now, calendar: calendar)
        } else {
            next.stage = max(item.stage - 1, 0)
            next.due = add(days: 1, to: now, calendar: calendar)
        }
        return next
    }

    /// How faded a tile looks: 0 until it is due, then rising to 1 after one more full interval.
    public static func fade(of item: ReviewItem, now: Date = Date()) -> Double {
        guard now >= item.due else { return 0 }
        let interval = Double(days(forStage: item.stage)) * 86_400
        let overdue = now.timeIntervalSince(item.due)
        return min(1, 0.35 + 0.65 * overdue / max(interval, 86_400))
    }

    public static func isDue(_ item: ReviewItem, now: Date = Date()) -> Bool { now >= item.due }

    /// Keep one slot for the oldest due tile. Up to two of the next slots
    /// can recover explicit misses. Never move a future item into a round.
    public static func dueItems(_ items: [ReviewItem], now: Date = Date(), limit: Int = 6,
                                prioritizing missed: Set<String> = []) -> [ReviewItem] {
        guard limit > 0 else { return [] }
        let due = items.filter { isDue($0, now: now) }.sorted {
            $0.due == $1.due ? $0.id < $1.id : $0.due < $1.due
        }
        guard let oldest = due.first, limit > 1, !missed.isEmpty else {
            return Array(due.prefix(limit))
        }
        let rest = due.dropFirst()
        let focus = rest.lazy.filter { missed.contains($0.id) }.prefix(min(2, limit - 1))
        let promoted = Set(focus.map(\.id))
        var round = [oldest]
        round.append(contentsOf: focus)
        let remaining = min(limit, due.count) - round.count
        if remaining > 0 {
            round.append(contentsOf: rest.lazy.filter { !promoted.contains($0.id) }.prefix(remaining))
        }
        return round
    }

    /// The next time anything becomes due, for the one local reminder.
    public static func nextDue(_ items: [ReviewItem], after now: Date = Date()) -> Date? {
        items.map(\.due).filter { $0 > now }.min()
    }

    static func add(days: Int, to date: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date.addingTimeInterval(Double(days) * 86_400)
    }
}
