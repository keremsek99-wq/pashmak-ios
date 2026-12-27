import StoreKit
import SwiftUI
import UserNotifications
import PashmakKit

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

    /// The free week as StoreKit reports it: when it ends and whether it will renew.
    /// Nil outside a free week. `day` counts from 0 on the purchase day.
    struct FreeWeekState: Equatable {
        let ends: Date
        let willRenew: Bool
        let day: Int
    }

    @Published private(set) var freeWeek: FreeWeekState?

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
                var yearlyGroup: String?
                for await entitlement in Transaction.currentEntitlements {
                    guard case .verified(let t) = entitlement, t.revocationDate == nil,
                          !t.isUpgraded, let p = Plan(rawValue: t.productID) else { continue }
                    // In Billing Grace Period the last transaction has expired while Apple retries the
                    // payment; the learner keeps Plus until the retry succeeds or the grace period ends.
                    if let exp = t.expirationDate, exp <= Date(), !(await Store.inGracePeriod(t)) { continue }
                    // Keep subscription management available if lifetime also exists.
                    if plan == nil || p != .lifetime { plan = p }
                    if p == .yearly { yearlyGroup = t.subscriptionGroupID }
                }
                var week: FreeWeekState?
                if let yearlyGroup { week = await Store.freeWeekState(group: yearlyGroup) }
                guard !self.refreshAgain else { continue }
                self.activePlan = plan
                self.hasPlus = plan != nil
                self.freeWeek = week
                self.noteFreeWeek(week)
                if self.hasPlus && self.phase == .pending { self.phase = .ready }
            } while self.refreshAgain
            self.refreshTask = nil
        }
        refreshTask = worker
        await worker.value
    }

    private static func inGracePeriod(_ t: StoreKit.Transaction) async -> Bool {
        guard let group = t.subscriptionGroupID,
              let statuses = try? await Product.SubscriptionInfo.status(for: group) else { return false }
        return statuses.contains { $0.state == .inGracePeriod }
    }

    private static func freeWeekState(group: String, now: Date = Date()) async -> FreeWeekState? {
        guard let statuses = try? await Product.SubscriptionInfo.status(for: group) else { return nil }
        for status in statuses where status.state == .subscribed {
            guard case .verified(let t) = status.transaction, t.productID == Plan.yearly.rawValue,
                  isFreeWeek(t), let ends = t.expirationDate, ends > now,
                  case .verified(let renewal) = status.renewalInfo else { continue }
            return FreeWeekState(ends: ends, willRenew: renewal.willAutoRenew,
                                 day: TrialRenewal.day(start: t.purchaseDate, now: now))
        }
        return nil
    }

    private static func isFreeWeek(_ t: StoreKit.Transaction) -> Bool {
        if #available(iOS 17.2, *) { return t.offer?.type == .introductory }
        return t.offerType == .introductory
    }

    /// Renewal off in the free week: count it once, and drop the day-5 reminder, which quotes a payment
    /// that will no longer happen. Turned back on: the reminder returns.
    private func noteFreeWeek(_ week: FreeWeekState?) {
        guard let week else { return }
        FreeWeek.renewalOff = !week.willRenew
        if !week.willRenew { Telemetry.record(.trialRenewalOff(day: week.day)) }
        Task { await TrialReminder.sync() }
    }

    /// The yearly plan's currency format at zero, for "Today" on the free-week timeline.
    var zeroPrice: String? {
        guard let yearly = products[.yearly] else { return nil }
        return Decimal(0).formatted(yearly.priceFormatStyle)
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
                if trial { await TrialReminder.begin(start: t.purchaseDate, price: product.displayPrice) }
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
