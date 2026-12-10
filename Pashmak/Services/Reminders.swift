import Foundation
import UserNotifications
import PashmakKit

/// At most one reminder a day, only when tiles are due, never about a streak.
enum Reminders {
    static let id = "pashmak.reglaze"

    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func reschedule(_ progress: LearnerProgress, now: Date = Date()) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard progress.remindersOn else { return }
        let items = Array(progress.reviews.values)
        let due = items.contains { ReviewSchedule.isDue($0, now: now) } ? now : ReviewSchedule.nextDue(items, after: now)
        guard let due else { return }
        let calendar = Calendar.current
        var fire = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: due) ?? due
        if fire <= now.addingTimeInterval(60 * 60) {
            fire = calendar.date(byAdding: .day, value: 1, to: fire) ?? fire
        }
        let content = UNMutableNotificationContent()
        content.title = L.t("A few tiles are fading", "Birkaç karo soluyor")
        content.body = L.t("Two minutes of re-glazing keeps them bright.", "İki dakikalık tekrar onları parlak tutar.")
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
