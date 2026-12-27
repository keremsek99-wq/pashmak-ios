import SwiftUI
import PashmakKit

/// The courtyard: every learned letter is a glazed tile; due tiles fade until they are re-glazed.
struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Destination: Identifiable {
        case lesson(SessionPlan)
        case message(ReadingPassage)

        var id: String {
            switch self {
            case .lesson(let plan): return plan.id
            case .message(let reading): return reading.id
            }
        }
    }

    @State private var running: Destination?
    @State private var offer = PlusReturn<Destination>()
    @State private var offerSource = FunnelSource.lesson
    @State private var renewalAsked = UserDefaults.standard.bool(forKey: TrialRenewal.askedKey)
    @State private var reglazing = false
    @State private var nameCard = false
    @State private var settings = false
    @State private var letterSheet: LetterItem?

    struct LetterItem: Identifiable {
        let char: Character
        var id: String { String(char) }
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    private var hasPlus: Bool { store.lessonAccess }

    private func open(_ destination: Destination) {
        guard running == nil, !offer.isPresented else { return }
        let allowed: Bool
        switch destination {
        case .lesson(let plan):
            guard model.nextSession?.id == plan.id else { return }
            allowed = Access.isOpen(plan, hasPlus: hasPlus)
        case .message(let reading):
            guard model.progress.canRead(reading, hasPlus: true) else { return }
            allowed = model.progress.canRead(reading, hasPlus: hasPlus)
        }
        if allowed {
            running = destination
        } else {
            switch destination {
            case .lesson: offerSource = FunnelSource.lesson
            case .message: offerSource = FunnelSource.reading
            }
            Telemetry.record(.freeLimitReached)
            offer.present(destination)
        }
    }

    private func resumeAfterUnlock() {
        // Recheck both entitlement and the current lesson/reading route.
        if let target = offer.take(hasPlus: hasPlus) { open(target) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if let week = store.freeWeek,
                   TrialRenewal.shouldAsk(willRenew: week.willRenew, alreadyAsked: renewalAsked) {
                    renewalCard(week)
                }
                if model.nowruzSeason { nowruzCard }
                board
                if !model.dueReviews.isEmpty { reglazeCard }
                nextCard
                nameCardEntry
                Text(L.t("Missed a day? Nothing breaks. Tiles only fade a little.",
                         "Bir gün mü kaçtı? Hiçbir şey bozulmaz. Karolar yalnızca biraz solar."))
                    .font(Face.ui(13, weight: .regular))
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(item: $running) { destination in
            switch destination {
            case .lesson(let plan):
                SessionView(plan: plan) { running = nil }
            case .message(let reading):
                ReadingSessionView(passage: reading) { running = nil }
            }
        }
        .fullScreenCover(isPresented: $reglazing) {
            ReglazeView { reglazing = false }
        }
        .fullScreenCover(isPresented: Binding(
            get: { offer.isPresented },
            set: { if !$0 { offer.close(unlocked: false) } }
        ), onDismiss: resumeAfterUnlock) {
            PaywallView(context: .locked, source: offerSource, onUnlock: { offer.close(unlocked: true) }) {
                offer.close(unlocked: false)
            }
        }
        .sheet(isPresented: $nameCard) { NameCardView() }
        .sheet(isPresented: $settings) { SettingsView() }
        .sheet(item: $letterSheet) { item in LetterSheet(char: item.char) }
        .sheet(isPresented: $model.showNowruz) { NowruzView() }
    }

    /// Once, when the free week's renewal is off: when Plus ends, that nothing will be charged,
    /// and an optional question with fixed answers. No offer, no link back to the plans.
    private func renewalCard(_ week: Store.FreeWeekState) -> some View {
        let date = week.ends.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: L.language.rawValue)))
        return VStack(alignment: .leading, spacing: 6) {
            Text(L.t("Plus stays on until \(date)", "Plus \(date) tarihine kadar açık",
                de: "Plus bleibt bis zum \(date) aktiv",
                ru: "Plus работает до \(date)",
                es: "Plus sigue activo hasta el \(date)",
                fr: "Plus reste actif jusqu’au \(date)"))
                .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
            Text(L.t("Renewal is off, so nothing will be charged. If you have a moment: what made you turn it off?",
                     "Yenileme kapalı, ücret alınmayacak. Bir dakikan varsa: yenilemeyi neden kapattın?"))
                .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
            ForEach(TrialRenewal.reasons, id: \.self) { reason in
                Button(reasonTitle(reason)) { answerRenewal(reason) }
                    .buttonStyle(QuietButtonStyle())
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(L.t("Skip", "Geç")) { answerRenewal(TrialRenewal.skip) }
                .buttonStyle(QuietButtonStyle())
                .opacity(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
    }

    private func reasonTitle(_ reason: String) -> String {
        switch reason {
        case "price": return L.t("Too expensive", "Çok pahalı")
        case "time": return L.t("No time to use it", "Kullanmaya vaktim yok")
        case "fit": return L.t("Not what I expected", "Beklediğim gibi değil")
        case "trying": return L.t("I was only trying it", "Sadece denemek istedim")
        default: return L.t("I'll decide before it ends", "Bitmeden karar vereceğim")
        }
    }

    private func answerRenewal(_ reason: String) {
        UserDefaults.standard.set(true, forKey: TrialRenewal.askedKey)
        Telemetry.record(.cancelReason(reason))
        withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { renewalAsked = true }
    }

    private var nowruzCard: some View {
        Button { model.showNowruz = true } label: {
            HStack(spacing: 14) {
                Text(Nowruz.greeting.text)
                    .font(Face.persian(22, weight: 700))
                    .foregroundStyle(Palette.primaryText)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.saffron))
                VStack(alignment: .leading, spacing: 2) {
                    Text(L.t("Nowruz is here", "Nevruz geldi"))
                        .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    Text(L.t("Seven words with س, free for everyone", "س ile yedi kelime, herkese ücretsiz"))
                        .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.ink2)
            }
            .card(padding: 14)
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L.t("Your courtyard", "Avlun"))
                    .font(Face.display(32))
                    .foregroundStyle(Palette.ink)
                Text(L.t("\(model.progress.learnedLetterCount) of \(Script.alphabetSize) letters set", "\(Script.alphabetSize) harften \(model.progress.learnedLetterCount) tanesi yerinde",
                    de: "\(model.progress.learnedLetterCount) von \(Script.alphabetSize) Buchstaben sitzen",
                    ru: "Выучено букв: \(model.progress.learnedLetterCount) из \(Script.alphabetSize)",
                    es: "\(model.progress.learnedLetterCount) de \(Script.alphabetSize) letras aprendidas",
                    fr: "\(model.progress.learnedLetterCount) lettres sur \(Script.alphabetSize) acquises"))
                    .font(Face.ui(15, weight: .medium))
                    .foregroundStyle(Palette.ink2)
            }
            Spacer()
            Button { settings = true } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Palette.ink2)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(L.t("Settings", "Ayarlar"))
        }
        .padding(.top, 12)
    }

    private var board: some View {
        let learned = Set(model.progress.learnedLetters)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Curriculum.allLetters, id: \.self) { char in
                let state = model.state(of: char)
                Button {
                    if case .locked = state { return }
                    letterSheet = LetterItem(char: char)
                } label: {
                    // Keep the six-column board. A 50 pt tile can exceed its cell on narrow phones.
                    GeometryReader { cell in
                        TileView(glyph: String(char), size: min(50, cell.size.width), state: state)
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 50)
                }
                .buttonStyle(.plain)
                .disabled(!learned.contains(char))
                .accessibilityLabel(label(for: char, state: state))
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .card(padding: 14)
    }

    private func label(for char: Character, state: TileState) -> String {
        let name = Script.letter(char)?.name ?? String(char)
        switch state {
        case .locked: return L.t("\(name), not learned yet", "\(name), henüz öğrenilmedi",
            de: "\(name), noch nicht gelernt",
            ru: "\(name), ещё не выучена",
            es: "\(name), aún sin aprender",
            fr: "\(name), pas encore apprise")
        case .faded: return L.t("\(name), fading", "\(name), soluyor",
            de: "\(name), verblasst",
            ru: "\(name), тускнеет",
            es: "\(name), perdiendo brillo",
            fr: "\(name), en train de pâlir")
        default: return name
        }
    }

    private var reglazeCard: some View {
        let due = model.dueCount
        return HStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Palette.saffron)
            VStack(alignment: .leading, spacing: 2) {
                // A long break leaves many tiles due; the card names one small step, not the whole pile.
                Text(due > 6 ? L.t("Some tiles are fading", "Bazı karolar soluyor") : L.t("\(due) tiles to re-glaze", "\(due) karo tekrar bekliyor",
                    de: "Zum Nachglasieren: \(due)",
                    ru: "К повтору: \(Localized.russianCount(due, "плитка", "плитки", "плиток"))",
                    es: "Azulejos por reesmaltar: \(due)",
                    fr: "Carreaux à réémailler : \(due)"))
                    .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                Text(due > 6 ? L.t("Re-glaze 6 in about 2 minutes", "6 tanesi yaklaşık 2 dakika") : L.t("About 2 minutes", "Yaklaşık 2 dakika"))
                    .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
            }
            Spacer()
            Button(L.t("Re-glaze", "Tekrarla")) { reglazing = true }
                .buttonStyle(QuietButtonStyle())
        }
        .card(padding: 14)
    }

    @ViewBuilder private var nextCard: some View {
        if let next = model.nextSession {
            let open = Access.isOpen(next, hasPlus: hasPlus)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(L.t("Unit \(next.unit) · session \(next.index + 1) of 3", "Ünite \(next.unit) · oturum \(next.index + 1) / 3",
                        de: "Lektion \(next.unit) · Einheit \(next.index + 1) von 3",
                        ru: "Раздел \(next.unit) · занятие \(next.index + 1) из 3",
                        es: "Unidad \(next.unit) · sesión \(next.index + 1) de 3",
                        fr: "Unité \(next.unit) · séance \(next.index + 1) sur 3"))
                        .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.ink2)
                    Spacer()
                    Text(L.t("This week \(min(model.progress.sessionsThisWeek(), 3))/3", "Bu hafta \(min(model.progress.sessionsThisWeek(), 3))/3",
                        de: "Diese Woche \(min(model.progress.sessionsThisWeek(), 3))/3",
                        ru: "На этой неделе \(min(model.progress.sessionsThisWeek(), 3))/3",
                        es: "Esta semana \(min(model.progress.sessionsThisWeek(), 3))/3",
                        fr: "Cette semaine \(min(model.progress.sessionsThisWeek(), 3))/3"))
                        .font(Face.ui(13, weight: .medium)).foregroundStyle(Palette.ink2)
                }
                if !next.newLetters.isEmpty {
                    HStack(spacing: 10) {
                        Text(L.t("Next letters", "Sıradaki harfler"))
                            .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                        Spacer()
                        Text(next.newLetters.map(String.init).joined(separator: " "))
                            .font(Face.persian(28, weight: 700)).foregroundStyle(Palette.turquoise)
                    }
                } else {
                    Text(L.t("Join, read, and finish the unit with a real line.", "Birleştir, oku ve üniteyi gerçek bir cümleyle bitir."))
                        .font(Face.ui(16, weight: .medium)).foregroundStyle(Palette.ink)
                }
                let draft = model.progress.lessonDraft
                let action = draft?.id == next.id && draft?.hasProgress == true
                    ? L.t("Continue session", "Oturuma devam et")
                    : L.t("Start session", "Oturumu başlat")
                Button(open ? action : L.t("Open Pashmak Plus", "Pashmak Plus'ı aç")) {
                    self.open(.lesson(next))
                }
                .buttonStyle(PrimaryButtonStyle())
                if !open {
                    Text(L.t("Units 1 and 2 are free. Plus opens units 3 to 8.", "Ünite 1 ve 2 ücretsiz. Plus, ünite 3–8'i açar."))
                        .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
            }
            .card()
        } else {
            CourtyardReadings(progress: model.progress, hasPlus: hasPlus) { reading in
                open(.message(reading))
            }
        }
    }

    private var nameCardEntry: some View {
        Button { nameCard = true } label: {
            HStack(spacing: 14) {
                Text(model.progress.nameInPersian.isEmpty ? "نام" : model.progress.nameInPersian)
                    .font(Face.persian(22, weight: 700))
                    .foregroundStyle(Palette.onTile)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 64, height: 48)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.lapis))
                VStack(alignment: .leading, spacing: 2) {
                    Text(L.t("Your name in Persian", "Adın Farsça"))
                        .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                    Text(L.t("Make a card to share", "Paylaşmak için kart yap"))
                        .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.ink2)
            }
            .card(padding: 14)
        }
        .buttonStyle(.plain)
    }
}

/// A learned letter, up close: forms and name.
struct LetterSheet: View {
    var char: Character
    @EnvironmentObject private var speaker: Speaker

    var body: some View {
        VStack(spacing: 16) {
            Text(Script.letter(char)?.name ?? "")
                .font(Face.display(32)).foregroundStyle(Palette.ink)
                .padding(.top, 24)
            HearButton(text: Script.letter(char)?.spokenName ?? "")
            HStack(spacing: 10) {
                ForEach(Array(Script.forms(of: char).reversed()), id: \.self) { form in
                    TileView(glyph: Script.glyph(char, form: form), caption: form.label, size: 64, state: .learned)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            let words = Curriculum.units.flatMap(\.words).filter { Script.letterChars(of: $0.text).contains(char) }.prefix(3)
            ForEach(Array(words), id: \.text) { word in
                HStack {
                    Text(L.t(word.meaning, word.meaningTR))
                        .font(Face.ui(15, weight: .medium)).foregroundStyle(Palette.ink2)
                    Spacer()
                    Text(word.text).font(Face.persian(26, weight: 700)).foregroundStyle(Palette.ink)
                }
                .padding(.horizontal, 24)
            }
            Spacer()
        }
        .background(Palette.background.ignoresSafeArea())
        .presentationDetents([.medium])
    }
}
