import Foundation
import UserNotifications
import PashmakKit

/// At most one reminder a day, only when tiles are due, never about a streak.
enum Reminders {
    static let id = "pashmak.reglaze"

    /// Returns when the reminder will fire, or nil when none is scheduled.
    @discardableResult
    static func reschedule(_ progress: LearnerProgress, now: Date = Date()) async -> Date? {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard progress.remindersOn else { return nil }
        let items = Array(progress.reviews.values)
        let due = items.contains { ReviewSchedule.isDue($0, now: now) } ? now : ReviewSchedule.nextDue(items, after: now)
        guard let due else { return nil }
        let calendar = Calendar.current
        guard let fire = ReviewSchedule.reminderDate(due: due, now: now, calendar: calendar) else { return nil }
        let content = UNMutableNotificationContent()
        content.title = L.t("A few tiles are fading", "Birkaç karo soluyor")
        content.body = L.t("Two minutes of re-glazing keeps them bright.", "İki dakikalık tekrar onları parlak tutar.")
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        return fire
    }
}
