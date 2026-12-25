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

    let context: Context
    /// Where the offer was opened from, for the funnel counts (FunnelSource).
    let source: String
    private let onClose: () -> Void
    private let onUnlock: () -> Void

    init(context: Context, source: String, onUnlock: (() -> Void)? = nil, onClose: @escaping () -> Void) {
        self.context = context
        self.source = source
        self.onUnlock = onUnlock ?? onClose
        self.onClose = onClose
    }

    @EnvironmentObject private var store: Store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var plan: Store.Plan = .yearly
    @State private var didClose = false
    @State private var didAppear = false

    private func closeOnce(unlocked: Bool) {
        guard !didClose else { return }
        didClose = true
        if !unlocked && !demo { Telemetry.record(.paywallClosed(source)) }
        if unlocked { onUnlock() } else { onClose() }
    }

    private var paidUnits: [CourseUnit] { Curriculum.units.filter { $0.id > Access.freeUnits } }
    private var paidLetters: Int { paidUnits.flatMap(\.letters).filter(Script.countsAsLetter).count }
    private var readingCount: Int { ReadingCatalog.all.count }
    private var paidWords: Int { paidUnits.reduce(0) { $0 + $1.words.count } }

    private var offersFreeWeek: Bool { demo || (!store.hasPlus && store.trialEligible) }
    private var showsTrial: Bool { plan == .yearly && offersFreeWeek }

    // If a partial response omits the selected plan, keep the selection and
    // expose the existing retry action. Never silently switch the offer.
    private var missingPlan: Bool {
        guard !demo, !store.hasPlus, store.products[plan] == nil else { return false }
        switch store.phase {
        case .ready, .failed, .unavailable: return true
        case .loading, .purchasing, .pending: return false
        }
    }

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
    private var zero: String? { demo ? "$0.00" : store.zeroPrice }
    private var saving: Int? { demo ? 58 : store.yearlySaving }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton(action: { closeOnce(unlocked: false) })
            }
            .padding(.horizontal, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(L.t("Every letter. Then every word.", "Önce her harf. Sonra her kelime."))
                        .font(Face.display(32))
                        .foregroundStyle(Palette.ink)
                    VStack(alignment: .leading, spacing: 12) {
                        benefit(glyph: "پ", context == .onboarding
                            ? L.t("The first \(Access.freeSessionCount) sessions are free. Close to start.", "İlk \(Access.freeSessionCount) ders ücretsiz. Kapatıp başlayabilirsin.",
                                de: "Die ersten \(Access.freeSessionCount) Einheiten sind kostenlos. Schließen und loslegen.",
                                ru: "Первые \(Localized.russianCount(Access.freeSessionCount, "занятие", "занятия", "занятий")) бесплатны. Закройте, чтобы начать.",
                                es: "Las primeras \(Access.freeSessionCount) sesiones son gratis. Cierra para empezar.",
                                fr: "Les \(Access.freeSessionCount) premières séances sont gratuites. Ferme pour commencer.")
                            : L.t("All forms of all 32 letters", "32 harfin tüm yazılış biçimleri"))
                        benefit(glyph: "خونه", L.t("Written and spoken Persian, side by side", "Yazı Farsçası ve konuşma Farsçası yan yana"))
                        benefit(glyph: "۸", L.t("Units 3 to 8: \(paidLetters) more letters, \(paidWords) words. Then \(readingCount) short readings.", "Ünite 3–8: \(paidLetters) harf daha, \(paidWords) kelime. Ardından \(readingCount) kısa okuma.",
                            de: "Lektion 3 bis 8: \(paidLetters) weitere Buchstaben, \(paidWords) Wörter. Danach \(readingCount) kurze Lesetexte.",
                            ru: "Разделы 3–8: ещё \(Localized.russianCount(paidLetters, "буква", "буквы", "букв")) и \(Localized.russianCount(paidWords, "слово", "слова", "слов")). Затем \(Localized.russianCount(readingCount, "короткий текст", "коротких текста", "коротких текстов")).",
                            es: "Unidades 3 a 8: \(paidLetters) letras más y \(paidWords) palabras. Luego, \(readingCount) lecturas breves.",
                            fr: "Unités 3 à 8 : \(paidLetters) lettres de plus, \(paidWords) mots. Puis \(readingCount) lectures courtes."))
                    }
                    if showsTrial { timeline }
                    VStack(spacing: 10) {
                        planRow(.yearly)
                        planRow(.monthly)
                        planRow(.lifetime)
                    }
                    if missingPlan {
                        Text(L.t("Plans could not load. Check your connection and try again.",
                                 "Planlar yüklenemedi. Bağlantını kontrol edip tekrar dene."))
                            .font(Face.ui(14, weight: .regular))
                            .foregroundStyle(Palette.pomegranate)
                        Button(L.t("Try again", "Tekrar dene")) { Task { await store.load() } }
                            .buttonStyle(QuietButtonStyle())
                    }
                    if !missingPlan, case .failed(let message) = store.phase {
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
                if dynamicTypeSize.isAccessibilitySize { checkout }
            }
            if !dynamicTypeSize.isAccessibilitySize { checkout }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            if !demo && store.hasPlus {
                closeOnce(unlocked: true)
                return
            }
            guard !didAppear else { return }
            didAppear = true
            if !demo { store.beginOffer() }
            if !demo { Telemetry.record(.paywallShown(source)) }
        }
        .onChange(of: store.hasPlus) { _, unlocked in
            // Only the visible offer may act on a verified purchase, restore or
            // approval. An old purchase task never closes a later presentation.
            if unlocked && !demo { closeOnce(unlocked: true) }
        }
    }

    // Keep the footer fixed at normal sizes. In larger accessibility sizes the
    // terms and restore action must fit without pushing the offers offscreen.
    /// Restore, Terms and Privacy on one line when they fit, stacked otherwise (large text, long languages).
    @ViewBuilder private var footer: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 4) { footerLinks }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { footerLinks.lineLimit(1) }
                VStack(spacing: 4) { footerLinks }
            }
        }
    }

    @ViewBuilder private var footerLinks: some View {
        // Short form of Restore Purchases here: next to Terms and Privacy the meaning is clear.
        Button(L.t("Restore Purchases", "Satın alımları geri yükle",
                   de: "Wiederherstellen", ru: "Восстановить", es: "Restaurar compras", fr: "Restaurer")) {
            guard !demo else { return }
            Task { if !didClose { await store.restore() } }
        }
        .disabled(!store.canRestore)
        Link(L.t("Terms", "Koşullar"), destination: Links.terms)
        // "Приватность": the full Russian word does not fit next to the other two links.
        Link(L.t("Privacy", "Gizlilik", de: "Datenschutz", ru: "Приватность", es: "Privacidad", fr: "Confidentialité"),
             destination: Links.privacy)
    }

    private var checkout: some View {
        VStack(spacing: 8) {
            Button(store.hasPlus ? L.t("You have Plus", "Plus açık") : ctaTitle) {
                guard !demo else { return }
                let selected = plan
                if store.canBuy(selected) { Telemetry.record(.buyTapped(selected.funnelName)) }
                Task { if !didClose { await store.buy(selected) } }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!demo && !store.canBuy(plan))
            Text(finePrint)
                .font(Face.ui(12, weight: .regular))
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            footer
            .buttonStyle(QuietButtonStyle())
            .font(Face.ui(13, weight: .semibold))
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }

    private var ctaTitle: String {
        if showsTrial { return L.t("Start 7 days free", "7 gün ücretsiz başla") }
        return L.t("Continue", "Devam")
    }

    private var finePrint: String {
        let yearly = price(.yearly)
        let monthly = price(.monthly)
        switch plan {
        case .yearly where offersFreeWeek:
            return L.t("7 days free, then \(yearly) a year. Renews automatically unless you cancel in Settings at least 24 hours before.", "7 gün ücretsiz, sonra yıllık \(yearly). Yenilemeden en az 24 saat önce Ayarlar'dan iptal etmezsen otomatik yenilenir.",
                de: "7 Tage kostenlos, danach \(yearly) pro Jahr. Verlängert sich automatisch, wenn du nicht spätestens 24 Stunden vorher in den Einstellungen kündigst.",
                ru: "7 дней бесплатно, затем \(yearly) в год. Продлевается автоматически, если не отменить в Настройках не позднее чем за 24 часа.",
                es: "7 días gratis y luego \(yearly) al año. Se renueva automáticamente salvo que canceles en Ajustes al menos 24 horas antes.",
                fr: "7 jours gratuits, puis \(yearly) par an. Renouvellement automatique sauf résiliation dans Réglages au moins 24 heures avant.")
        case .yearly:
            return L.t("\(yearly) a year. Renews automatically until you cancel in Settings.", "Yıllık \(yearly). Ayarlar'dan iptal edene kadar otomatik yenilenir.",
                de: "\(yearly) pro Jahr. Verlängert sich automatisch, bis du in den Einstellungen kündigst.",
                ru: "\(yearly) в год. Продлевается автоматически, пока вы не отмените в Настройках.",
                es: "\(yearly) al año. Se renueva automáticamente hasta que canceles en Ajustes.",
                fr: "\(yearly) par an. Se renouvelle automatiquement jusqu’à résiliation dans Réglages.")
        case .monthly:
            return L.t("\(monthly) a month. Renews automatically until you cancel in Settings.", "Aylık \(monthly). Ayarlar'dan iptal edene kadar otomatik yenilenir.",
                de: "\(monthly) pro Monat. Verlängert sich automatisch, bis du in den Einstellungen kündigst.",
                ru: "\(monthly) в месяц. Продлевается автоматически, пока вы не отмените в Настройках.",
                es: "\(monthly) al mes. Se renueva automáticamente hasta que canceles en Ajustes.",
                fr: "\(monthly) par mois. Se renouvelle automatiquement jusqu’à résiliation dans Réglages.")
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

    /// What is paid when: nothing today, the yearly price on day 7. The store's own prices and currency.
    private var timeline: some View {
        HStack(alignment: .top, spacing: 8) {
            step(L.t("Today", "Bugün"), L.t("Plus is active", "Plus açılır"), amount: zero, first: true)
            step(L.t("Day 5", "5. gün"), L.t("Reminder if allowed", "İzinle hatırlatma"))
            step(L.t("Day 7", "7. gün"), L.t("First payment", "İlk ödeme"), amount: price(.yearly))
        }
        .card(padding: 14)
    }

    private func step(_ title: String, _ detail: String, amount: String? = nil, first: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Circle().fill(first ? Palette.saffron : Palette.line).frame(width: 10, height: 10)
            Text(title).font(Face.ui(14, weight: .bold)).foregroundStyle(Palette.ink)
            Text(detail).font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
            if let amount {
                Text(amount).font(Face.ui(14, weight: .bold)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func planRow(_ p: Store.Plan) -> some View {
        let on = plan == p
        return Button {
            Haptic.tap()
            if p != plan && !demo { Telemetry.record(.planSelected(p.funnelName)) }
            plan = p
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(on ? Palette.turquoise : Palette.ink2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title(p)).font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    if p == .yearly, let perMonth {
                        Text(L.t("\(perMonth) a month", "Aylık \(perMonth)",
                            de: "\(perMonth) pro Monat",
                            ru: "\(perMonth) в месяц",
                            es: "\(perMonth) al mes",
                            fr: "\(perMonth) par mois"))
                            .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.turquoise)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(price(p)).font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    if p == .yearly, let saving {
                        Text(L.t("SAVE \(saving)%", "%\(saving) TASARRUF",
                            de: "\(saving) % SPAREN",
                            ru: "СКИДКА \(saving)%",
                            es: "AHORRA UN \(saving) %",
                            fr: "ÉCONOMISE \(saving) %"))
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
        case .yearly: return offersFreeWeek ? L.t("Yearly · 7 days free", "Yıllık · 7 gün ücretsiz") : L.t("Yearly", "Yıllık")
        case .monthly: return L.t("Monthly", "Aylık")
        case .lifetime: return L.t("Lifetime · pay once", "Ömür boyu · tek ödeme")
        }
    }
}
