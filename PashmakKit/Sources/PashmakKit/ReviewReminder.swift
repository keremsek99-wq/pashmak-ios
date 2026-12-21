import Foundation

extension ReviewSchedule {
    /// Keep the usual evening slot and one-hour buffer, but never notify before a card is due.
    public static func reminderDate(due: Date, now: Date, calendar: Calendar) -> Date? {
        guard let evening = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: max(now, due)) else {
            return nil
        }
        let earliest = now.addingTimeInterval(3600)
        if evening >= due && evening > earliest { return evening }
        return calendar.nextDate(after: max(earliest, due),
                                 matching: DateComponents(hour: 19, minute: 0, second: 0),
                                 matchingPolicy: .nextTime)
    }
}
