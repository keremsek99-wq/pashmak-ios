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

        /// The plan name the funnel counts use.
        var funnelName: String {
            switch self {
            case .yearly: return "yearly"
            case .monthly: return "monthly"
            case .lifetime: return "lifetime"
            }
        }
    }

    enum Phase: Equatable {
        case loading, ready, unavailable, purchasing, pending
        case failed(String)
    }

    @Published private(set) var products: [Plan: Product] = [:]
    @Published private(set) var hasPlus = false
    @Published private(set) var activePlan: Plan?
    @Published private(set) var trialEligible = false
    @Published private(set) var phase: Phase = .loading
    @Published private(set) var restoring = false

    var lessonAccess: Bool {
        #if DEBUG
        if Demo.screen != nil && Demo.plus { return true }
        #endif
        return hasPlus
    }

    private var updates: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private var refreshAgain = false

    init() {
        updates = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let t) = update, Plan(rawValue: t.productID) != nil {
                    await t.finish()
                    await self?.refresh()
                }
            }
        }
        Task { await load() }
    }

    deinit { updates?.cancel() }

    private var loadingProducts = false

    func load() async {
        guard !loadingProducts, phase != .purchasing, phase != .pending else { return }
        loadingProducts = true
        defer { loadingProducts = false }
        phase = .loading
        trialEligible = false
        await refresh()
        do {
            let found = try await Product.products(for: Plan.allCases.map(\.rawValue))
            var map: [Plan: Product] = [:]
            for p in found { if let plan = Plan(rawValue: p.id) { map[plan] = p } }
            // The paywall describes exactly seven free days. Eligibility on its own
            // doesn't tell us whether the current storefront offers that trial.
            if let sub = map[.yearly]?.subscription, let offer = sub.introductoryOffer,
               offer.paymentMode == .freeTrial,
               (offer.period.unit == .week && offer.period.value == 1) ||
               (offer.period.unit == .day && offer.period.value == 7) {
                trialEligible = await sub.isEligibleForIntroOffer
            }
            products = map
            phase = map.isEmpty ? .unavailable : .ready
        } catch {
            products = [:]
            phase = .unavailable
        }
    }

    /// The scene, transaction listener and purchase flow can all refresh at
    /// once. Discard a superseded snapshot and let every caller await the
    /// same final scan before acting on hasPlus.
    func refresh() async {
        if let refreshTask {
            refreshAgain = true
            await refreshTask.value
            return
        }
        let worker = Task { @MainActor in
            repeat {
                self.refreshAgain = false
                var plan: Plan?
                for await entitlement in Transaction.currentEntitlements {
                    guard case .verified(let t) = entitlement, t.revocationDate == nil,
                          !t.isUpgraded, let p = Plan(rawValue: t.productID) else { continue }
                    if let exp = t.expirationDate, exp <= Date() { continue }
                    // Keep subscription management available if lifetime also exists.
                    if plan == nil || p != .lifetime { plan = p }
                }
                guard !self.refreshAgain else { continue }
                self.activePlan = plan
                self.hasPlus = plan != nil
                if self.hasPlus && self.phase == .pending { self.phase = .ready }
            } while self.refreshAgain
            self.refreshTask = nil
        }
        refreshTask = worker
        await worker.value
    }

    /// A declined Ask to Buy request may never deliver a transaction.
    /// A fresh visit allows an explicit retry. Approval is still observed
    /// by the app-wide listener and never inferred from this UI reset.
    func beginOffer() {
        if phase == .pending { phase = .ready }
    }

    var canRestore: Bool { !restoring && phase != .purchasing }

    func canBuy(_ plan: Plan) -> Bool {
        guard !restoring, !hasPlus, products[plan] != nil else { return false }
        switch phase {
        case .ready, .failed: return true
        case .loading, .unavailable, .purchasing, .pending: return false
        }
    }

    func buy(_ plan: Plan) async {
        guard canBuy(plan), let product = products[plan] else { return }
        let startsTrial = plan == .yearly && trialEligible
        phase = .purchasing
        do {
            switch try await product.purchase() {
            case .success(let result):
                guard case .verified(let t) = result, t.productID == plan.rawValue else {
                    phase = .failed(L.t("The purchase could not be verified.", "Satın alma doğrulanamadı."))
                    Telemetry.record(.purchaseFailed)
                    return
                }
                await t.finish()
                await refresh()
                guard hasPlus, t.revocationDate == nil, !t.isUpgraded,
                      t.expirationDate.map({ $0 > Date() }) ?? true else {
                    phase = .failed(L.t("Plus could not be confirmed. Try Restore Purchases.",
                                        "Plus doğrulanamadı. Satın alımları geri yüklemeyi dene."))
                    Telemetry.record(.purchaseFailed)
                    return
                }
                phase = .ready
                let trial = startsTrial && t.offerType == .introductory
                if trial { trialEligible = false }
                Telemetry.record(trial ? .trialStarted(plan.funnelName) : .purchaseSuccess(plan.funnelName))
                if trial { await TrialReminder.schedule(from: t.purchaseDate) }
            case .pending:
                phase = hasPlus ? .ready : .pending
            case .userCancelled:
                phase = .ready
                Telemetry.record(.purchaseCancelled)
            @unknown default:
                phase = .ready
            }
        } catch StoreKitError.userCancelled {
            phase = .ready
            Telemetry.record(.purchaseCancelled)
        } catch {
            phase = .failed(error.localizedDescription)
            Telemetry.record(.purchaseFailed)
        }
    }

    func restore() async {
        guard canRestore else { return }
        restoring = true
        defer { restoring = false }
        Telemetry.record(.restoreTapped)
        let hadPlus = hasPlus
        var errorMessage: String?
        do {
            try await AppStore.sync()
        } catch StoreKitError.userCancelled {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
        await refresh()
        if hasPlus && !hadPlus { Telemetry.record(.restoreSuccess) }
        guard !hasPlus, phase != .pending, phase != .loading else { return }
        phase = .failed(errorMessage ?? L.t("No active Plus purchase was found.",
                                            "Etkin bir Plus satın alımı bulunamadı."))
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
