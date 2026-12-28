import Foundation

/// Dates for the free week: the day-5 reminder the paywall promises, and one quiet nudge back
/// to the next session on days 1 to 3 when the learner has not come back since the last one.
/// The purchase day is day 0. Days are calendar days on the device.
public enum TrialWeek {
    public static let reminderOffset: TimeInterval = 5 * 86_400
    /// Nudges stop after day 3: day 5 has its own reminder, and more would be nagging.
    public static let nudgeDays = 3
    /// The same evening slot the re-glaze reminder uses.
    public static let nudgeHour = 19

    /// The day-5 reminder, or nil once it is less than a minute away.
    public static func reminderDate(start: Date, now: Date) -> Date? {
        let date = start.addingTimeInterval(reminderOffset)
        return date.timeIntervalSince(now) > 60 ? date : nil
    }

    /// 19:00 on the day after the last session (or after the purchase, if no session came since),
    /// while that evening is still on day 1, 2 or 3 and at least an hour away.
    /// Nil when it falls on the same day as `avoiding` (the re-glaze reminder): one reminder a day at most.
    public static func nudgeDate(start: Date, lastActivity: Date, now: Date, calendar: Calendar,
                                 avoiding other: Date? = nil) -> Date? {
        let from = max(start, lastActivity)
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: from)),
              let evening = calendar.date(bySettingHour: nudgeHour, minute: 0, second: 0, of: nextDay),
              let windowEnd = calendar.date(byAdding: .day, value: nudgeDays + 1, to: calendar.startOfDay(for: start))
        else { return nil }
        guard evening < windowEnd, evening > now.addingTimeInterval(3600) else { return nil }
        if let other, calendar.isDate(other, inSameDayAs: evening) { return nil }
        return evening
    }
}

/// The reminder offer on the session-finished screen: shown once per install, only while the
/// system has not asked about notifications yet, and not on a unit's last session, where the
/// rating prompt may appear.
public enum ReminderOffer {
    public static let defaultsKey = "pashmak.reminderOffer.shown"

    public static func shouldOffer(alreadyOffered: Bool, remindersOn: Bool, permissionUndecided: Bool, unitDone: Bool) -> Bool {
        !alreadyOffered && !remindersOn && permissionUndecided && !unitDone
    }
}

/// A free week whose renewal the learner turned off. Plus stays on until the week ends and nothing is
/// charged. The app says so once, and asks why, with fixed answers and a skip. Nothing else changes.
public enum TrialRenewal {
    public static let askedKey = "pashmak.trialRenewal.asked"
    /// The answers to "what made you turn off renewal?", in the order shown. No free text.
    public static let reasons = ["price", "time", "fit", "trying", "later"]
    public static let skip = "skip"

    /// Day of the free week by elapsed time: 0 on the purchase day, at most 6.
    public static func day(start: Date, now: Date) -> Int {
        max(0, min(6, Int(now.timeIntervalSince(start) / 86_400)))
    }

    public static func shouldAsk(willRenew: Bool, alreadyAsked: Bool) -> Bool {
        !willRenew && !alreadyAsked
    }
}
