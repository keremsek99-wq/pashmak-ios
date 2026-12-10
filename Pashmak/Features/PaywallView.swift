import SwiftUI
import StoreKit
import PashmakKit

enum Links {
    static let terms = URL(string: "https://keremsek99-wq.github.io/pashmak-ios/terms")!
    static let privacy = URL(string: "https://keremsek99-wq.github.io/pashmak-ios/privacy")!
    static let support = URL(string: "https://keremsek99-wq.github.io/pashmak-ios/")!
}

/// Pashmak Plus. Units 1 and 2 stay free; the paywall can always be closed.
struct PaywallView: View {
    enum Context { case onboarding, locked }

    var context: Context
    var onClose: () -> Void

    @EnvironmentObject private var store: Store
    @State private var plan: Store.Plan = .yearly

    private var paidUnits: [CourseUnit] { Curriculum.units.filter { $0.id > Access.freeUnits } }
    private var paidLetters: Int { paidUnits.flatMap(\.letters).filter(Script.countsAsLetter).count }
    private var paidWords: Int { paidUnits.reduce(0) { $0 + $1.words.count } }

    private var showsTrial: Bool { plan == .yearly && store.trialEligible }

    /// Debug screenshot mode shows the working USD prices, since a simulator launched from a script has no StoreKit file.
    private var demo: Bool {
        #if DEBUG
        return Demo.screen != nil
        #else
        return false
        #endif
    }

    private func price(_ p: Store.Plan) -> String {
        guard demo else { return store.price(p, fallback: "…") }
        switch p {
        case .yearly: return "$39.99"
        case .monthly: return "$7.99"
        case .lifetime: return "$69.99"
        }
    }

    private var perMonth: String? { demo ? "$3.33" : store.yearlyPerMonth }
    private var saving: Int? { demo ? 58 : store.yearlySaving }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.horizontal, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(L.t("Every letter. Then every word.", "Önce her harf. Sonra her kelime."))
                        .font(Face.display(32))
                        .foregroundStyle(Palette.ink)
                    VStack(alignment: .leading, spacing: 12) {
                        benefit(glyph: "پ", L.t("All 32 letters in their 4 forms", "32 harfin hepsi, 4 biçimiyle"))
                        benefit(glyph: "خونه", L.t("Written and spoken Persian, side by side", "Yazı Farsçası ve konuşma Farsçası yan yana"))
                        benefit(glyph: "۸", L.t("Units 3 to 8: \(paidLetters) more letters, \(paidWords) words, 6 real lines",
                                                 "Ünite 3–8: \(paidLetters) harf daha, \(paidWords) kelime, 6 gerçek cümle"))
                    }
                    if showsTrial { timeline }
                    VStack(spacing: 10) {
                        planRow(.yearly)
                        planRow(.monthly)
                        planRow(.lifetime)
                    }
                    if store.phase == .unavailable && !demo {
                        Text(L.t("Plans could not load. Check your connection and try again.",
                                 "Planlar yüklenemedi. Bağlantını kontrol edip tekrar dene."))
                            .font(Face.ui(14, weight: .regular))
                            .foregroundStyle(Palette.pomegranate)
                        Button(L.t("Try again", "Tekrar dene")) { Task { await store.load() } }
                            .buttonStyle(QuietButtonStyle())
                    }
                    if case .failed(let message) = store.phase {
                        Text(message).font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.pomegranate)
                    }
                    if store.phase == .pending {
                        Text(L.t("Waiting for approval. Plus opens as soon as it is approved.",
                                 "Onay bekleniyor. Onaylanınca Plus açılır."))
                            .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            VStack(spacing: 8) {
                Button(store.hasPlus ? L.t("You have Plus", "Plus açık") : ctaTitle) {
                    Task {
                        if await store.buy(plan) { onClose() }
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!demo && (store.products[plan] == nil || store.phase == .purchasing || store.hasPlus))
                Text(finePrint)
                    .font(Face.ui(12, weight: .regular))
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 18) {
                    Button(L.t("Restore Purchases", "Satın alımları geri yükle")) {
                        Task {
                            await store.restore()
                            if store.hasPlus { onClose() }
                        }
                    }
                    Link(L.t("Terms", "Koşullar"), destination: Links.terms)
                    Link(L.t("Privacy", "Gizlilik"), destination: Links.privacy)
                }
                .buttonStyle(QuietButtonStyle())
                .font(Face.ui(13, weight: .semibold))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear { Analytics.signal("paywall_view", ["context": context == .onboarding ? "onboarding" : "locked"]) }
    }

    private var ctaTitle: String {
        if showsTrial { return L.t("Start 7 days free", "7 gün ücretsiz başla") }
        return L.t("Continue", "Devam")
    }

    private var finePrint: String {
        let yearly = price(.yearly)
        let monthly = price(.monthly)
        switch plan {
        case .yearly where store.trialEligible:
            return L.t("Free for 7 days, then \(yearly) a year. Cancel in Settings at least 24 hours before day 7 and you pay nothing.",
                       "7 gün ücretsiz, sonra yıllık \(yearly). 7. günden en az 24 saat önce Ayarlar'dan iptal edersen hiç ödemezsin.")
        case .yearly:
            return L.t("\(yearly) a year. Renews automatically until you cancel in Settings.",
                       "Yıllık \(yearly). Ayarlar'dan iptal edene kadar otomatik yenilenir.")
        case .monthly:
            return L.t("\(monthly) a month. Renews automatically until you cancel in Settings.",
                       "Aylık \(monthly). Ayarlar'dan iptal edene kadar otomatik yenilenir.")
        case .lifetime:
            return L.t("One payment. No subscription.", "Tek ödeme. Abonelik yok.")
        }
    }

    private func benefit(glyph: String, _ text: String) -> some View {
        HStack(spacing: 14) {
            Text(glyph)
                .font(Face.persian(22, weight: 700))
                .foregroundStyle(Palette.onTile)
                .frame(width: 52, height: 44)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.lapis))
            Text(text)
                .font(Face.ui(16, weight: .medium))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var timeline: some View {
        HStack(alignment: .top, spacing: 8) {
            step(L.t("Today", "Bugün"), L.t("Everything opens", "Her şey açılır"), first: true)
            step(L.t("Day 5", "5. gün"), L.t("We remind you", "Hatırlatırız"))
            step(L.t("Day 7", "7. gün"), L.t("Trial ends", "Deneme biter"))
        }
        .card(padding: 14)
    }

    private func step(_ title: String, _ detail: String, first: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Circle().fill(first ? Palette.saffron : Palette.line).frame(width: 10, height: 10)
            Text(title).font(Face.ui(14, weight: .bold)).foregroundStyle(Palette.ink)
            Text(detail).font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func planRow(_ p: Store.Plan) -> some View {
        let on = plan == p
        return Button {
            Haptic.tap()
            plan = p
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(on ? Palette.turquoise : Palette.ink2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title(p)).font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    if p == .yearly, let perMonth {
                        Text(L.t("\(perMonth) a month", "Aylık \(perMonth)"))
                            .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(price(p)).font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    if p == .yearly, let saving {
                        Text(L.t("SAVE \(saving)%", "%\(saving) TASARRUF"))
                            .font(Face.ui(11, weight: .heavy))
                            .foregroundStyle(Palette.primaryText)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(Palette.saffron))
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 66)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.surface))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(on ? Palette.saffron : Palette.line, lineWidth: on ? 2.5 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func title(_ p: Store.Plan) -> String {
        switch p {
        case .yearly: return store.trialEligible ? L.t("Yearly · 7 days free", "Yıllık · 7 gün ücretsiz") : L.t("Yearly", "Yıllık")
        case .monthly: return L.t("Monthly", "Aylık")
        case .lifetime: return L.t("Lifetime · pay once", "Ömür boyu · tek ödeme")
        }
    }
}
