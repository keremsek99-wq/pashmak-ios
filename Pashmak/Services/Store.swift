import StoreKit
import SwiftUI
import UserNotifications

/// Pashmak Plus with StoreKit 2, no server. The yearly plan carries the 7-day free trial as an
/// introductory offer set up in App Store Connect. Prices shown are always the store's own.
@MainActor
final class Store: ObservableObject {
    enum Plan: String, CaseIterable {
        case yearly = "com.keremsekerci.pashmak.yearly"
        case monthly = "com.keremsekerci.pashmak.monthly"
        case lifetime = "com.keremsekerci.pashmak.lifetime"
    }

    enum Phase: Equatable {
        case loading, ready, unavailable, purchasing, pending
        case failed(String)
    }

    @Published private(set) var products: [Plan: Product] = [:]
    @Published private(set) var hasPlus = false
    @Published private(set) var activePlan: Plan?
    @Published private(set) var trialEligible = true
    @Published private(set) var phase: Phase = .loading

    private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let t) = update {
                    await t.finish()
                    await self?.refresh()
                }
            }
        }
        Task { await load() }
    }

    func load() async {
        await refresh()
        do {
            let found = try await Product.products(for: Plan.allCases.map(\.rawValue))
            var map: [Plan: Product] = [:]
            for p in found { if let plan = Plan(rawValue: p.id) { map[plan] = p } }
            products = map
            if let yearly = map[.yearly], let sub = yearly.subscription {
                trialEligible = await sub.isEligibleForIntroOffer
            }
            phase = map.isEmpty ? .unavailable : .ready
        } catch {
            phase = .unavailable
        }
    }

    func refresh() async {
        var access = false
        var plan: Plan?
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let t) = entitlement, t.revocationDate == nil, let p = Plan(rawValue: t.productID) else { continue }
            if let exp = t.expirationDate, exp < Date() { continue }
            access = true
            plan = p
        }
        hasPlus = access
        activePlan = plan
    }

    func buy(_ plan: Plan) async -> Bool {
        guard let product = products[plan], phase != .purchasing else { return false }
        let startsTrial = plan == .yearly && trialEligible
        phase = .purchasing
        do {
            switch try await product.purchase() {
            case .success(let result):
                if case .verified(let t) = result {
                    await t.finish()
                    if startsTrial { await TrialReminder.schedule() }
                    await refresh()
                    phase = .ready
                    Analytics.signal(startsTrial ? "trial_start" : "purchase", ["plan": plan.rawValue])
                    return true
                }
                phase = .failed(L.t("The purchase could not be verified.", "Satın alma doğrulanamadı."))
            case .pending:
                phase = .pending
            case .userCancelled:
                phase = .ready
            @unknown default:
                phase = .ready
            }
        } catch {
            phase = .failed(error.localizedDescription)
        }
        return false
    }

    func restore() async {
        try? await AppStore.sync()
        await refresh()
    }

    func price(_ plan: Plan, fallback: String) -> String {
        products[plan]?.displayPrice ?? fallback
    }

    /// The yearly price per month, in the store's own currency format.
    var yearlyPerMonth: String? {
        guard let yearly = products[.yearly] else { return nil }
        return (yearly.price / 12).formatted(yearly.priceFormatStyle)
    }

    /// Saving of yearly against twelve months of monthly, from the store's prices.
    var yearlySaving: Int? {
        guard let yearly = products[.yearly], let monthly = products[.monthly], monthly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.price / (monthly.price * 12)).doubleValue
        let saving = Int(((1 - ratio) * 100).rounded(.down))
        return saving > 0 ? saving : nil
    }
}

/// The paywall promises a reminder on day 5 of the free week. This keeps that promise with one local notification.
enum TrialReminder {
    static let id = "pashmak.trial.day5"

    static func schedule(from start: Date = Date()) async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
        let content = UNMutableNotificationContent()
        content.title = L.t("Your free week ends in 2 days", "Ücretsiz haftan 2 gün sonra bitiyor")
        content.body = L.t("Pashmak Plus starts on day 7. To cancel, open Settings, tap your name, then Subscriptions.",
                           "Pashmak Plus 7. gün başlar. İptal için Ayarlar'da adına, sonra Abonelikler'e dokun.")
        content.sound = .default
        let seconds = start.addingTimeInterval(5 * 24 * 60 * 60).timeIntervalSinceNow
        guard seconds > 60 else { return }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
