import Foundation
import UserNotifications
import PashmakKit

/// The system notification prompt. It appears once per install; the answer is counted only when it was asked now.
enum NotificationPermission {
    /// Asks if the person has not answered yet, otherwise returns the earlier answer without a prompt.
    static func request(source: String) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let before = await center.notificationSettings().authorizationStatus
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        if before == .notDetermined { Telemetry.record(.notifAnswered(granted, source)) }
        return granted
    }

    /// Whether a notification may be scheduled now, without asking.
    static func allowed() async -> Bool {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        switch status {
        case .authorized, .provisional, .ephemeral: return true
        default: return false
        }
    }

    static func undecided() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .notDetermined
    }
}

/// The free week as this device knows it: when it started, the yearly price the paywall showed,
/// and the letters set so far (kept current by AppModel) for the day-5 reminder.
enum FreeWeek {
    private static let startKey = "pashmak.trial.start"
    private static let priceKey = "pashmak.trial.price"
    private static let lettersKey = "pashmak.trial.letters"
    private static let renewalOffKey = "pashmak.trial.renewalOff"

    static var start: Date? {
        let seconds = UserDefaults.standard.double(forKey: startKey)
        return seconds > 0 ? Date(timeIntervalSince1970: seconds) : nil
    }

    static var price: String? { UserDefaults.standard.string(forKey: priceKey) }

    static var letters: Int {
        get { UserDefaults.standard.integer(forKey: lettersKey) }
        set { UserDefaults.standard.set(newValue, forKey: lettersKey) }
    }

    /// Set from StoreKit on every refresh during the free week.
    static var renewalOff: Bool {
        get { UserDefaults.standard.bool(forKey: renewalOffKey) }
        set { UserDefaults.standard.set(newValue, forKey: renewalOffKey) }
    }

    static func save(start: Date, price: String) {
        UserDefaults.standard.set(start.timeIntervalSince1970, forKey: startKey)
        UserDefaults.standard.set(price, forKey: priceKey)
    }
}

/// The paywall promises a reminder on day 5 of the free week. It says what the learner has done
/// so far, and when the yearly plan starts and what it costs. It does not walk them through cancelling.
enum TrialReminder {
    static let id = "pashmak.trial.day5"

    /// The free week has started: remember it, ask about notifications if never asked, then schedule
    /// the day-5 reminder and the first nudge back to the next session.
    static func begin(start: Date, price: String) async {
        FreeWeek.save(start: start, price: price)
        guard await NotificationPermission.request(source: FunnelNotif.trial) else { return }
        await schedule()
        await TrialNudge.reschedule(lastActivity: start, avoiding: nil, hasNextSession: true)
    }

    /// Keeps the letter count in the reminder current. Never asks for permission.
    static func update(letters: Int) async {
        FreeWeek.letters = letters
        guard FreeWeek.start != nil, await NotificationPermission.allowed() else { return }
        await schedule()
    }

    /// Follows the renewal switch: with renewal off there is no payment to remind about.
    static func sync() async {
        if FreeWeek.renewalOff {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        } else if FreeWeek.start != nil, await NotificationPermission.allowed() {
            await schedule()
        }
    }

    private static func schedule() async {
        guard !FreeWeek.renewalOff, let start = FreeWeek.start, let price = FreeWeek.price, !price.isEmpty,
              let fire = TrialWeek.reminderDate(start: start, now: Date()) else { return }
        let letters = FreeWeek.letters
        let content = UNMutableNotificationContent()
        content.title = L.t("Your free week ends in 2 days", "Ücretsiz haftan 2 gün sonra bitiyor")
        content.body = L.t("\(letters) of 32 letters set so far. Your yearly plan starts on day 7 at \(price).", "Şimdiye kadar 32 harfin \(letters) tanesi tamam. Yıllık planın 7. gün \(price) ile başlar.",
            de: "Schon \(letters) von 32 Buchstaben sitzen. Dein Jahresplan beginnt an Tag 7 für \(price).",
            ru: "Выучено букв: \(letters) из 32. Годовой план начнётся на 7-й день, цена — \(price).",
            es: "Ya tienes \(letters) de 32 letras. Tu plan anual empieza el día 7 por \(price).",
            fr: "Déjà \(letters) lettres sur 32 acquises. Ton forfait annuel commence le 7e jour pour \(price).")
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: fire.timeIntervalSinceNow, repeats: false)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}

/// One nudge back to the next session at 19:00 the day after the last one, on days 1 to 3 of the free week only.
/// Skipped on a day the re-glaze reminder already has, so there is never more than one reminder a day.
enum TrialNudge {
    static let id = "pashmak.trial.nudge"

    static func reschedule(lastActivity: Date, avoiding other: Date?, hasNextSession: Bool) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        let calendar = Calendar.current
        guard hasNextSession, let start = FreeWeek.start,
              let fire = TrialWeek.nudgeDate(start: start, lastActivity: lastActivity, now: Date(),
                                             calendar: calendar, avoiding: other),
              await NotificationPermission.allowed() else { return }
        let content = UNMutableNotificationContent()
        content.title = L.t("Your next session is ready", "Sıradaki oturumun hazır")
        content.body = L.t("New letters are waiting in your courtyard. About five minutes.",
                           "Yeni harfler avlunda seni bekliyor. Yaklaşık beş dakika.")
        content.sound = .default
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
