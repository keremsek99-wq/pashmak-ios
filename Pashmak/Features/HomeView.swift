import SwiftUI
import PashmakKit

/// The courtyard: every learned letter is a glazed tile; due tiles fade until they are re-glazed.
struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store

    @State private var running: SessionPlan?
    @State private var reglazing = false
    @State private var paywall = false
    @State private var nameCard = false
    @State private var settings = false
    @State private var letterSheet: LetterItem?

    struct LetterItem: Identifiable {
        let char: Character
        var id: String { String(char) }
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    private var hasPlus: Bool {
        #if DEBUG
        if Demo.plus { return true }
        #endif
        return store.hasPlus
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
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
        .fullScreenCover(item: $running) { plan in
            SessionView(plan: plan) { running = nil }
                .environmentObject(model)
        }
        .fullScreenCover(isPresented: $reglazing) {
            ReglazeView { reglazing = false }
        }
        .fullScreenCover(isPresented: $paywall) {
            PaywallView(context: .locked) { paywall = false }
        }
        .sheet(isPresented: $nameCard) { NameCardView() }
        .sheet(isPresented: $settings) { SettingsView() }
        .sheet(item: $letterSheet) { item in LetterSheet(char: item.char) }
        .sheet(isPresented: $model.showNowruz) { NowruzView() }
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
                Text(L.t("\(model.progress.learnedLetterCount) of \(Script.alphabetSize) letters set",
                         "\(Script.alphabetSize) harften \(model.progress.learnedLetterCount) tanesi yerinde"))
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
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Curriculum.allLetters, id: \.self) { char in
                let state = model.state(of: char)
                Button {
                    if case .locked = state { return }
                    letterSheet = LetterItem(char: char)
                } label: {
                    TileView(glyph: String(char), size: 50, state: state)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(label(for: char, state: state))
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .card(padding: 14)
    }

    private func label(for char: Character, state: TileState) -> String {
        let name = Script.letter(char)?.name ?? String(char)
        switch state {
        case .locked: return L.t("\(name), not learned yet", "\(name), henüz öğrenilmedi")
        case .faded: return L.t("\(name), fading", "\(name), soluyor")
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
                Text(due > 6 ? L.t("Some tiles are fading", "Bazı karolar soluyor") : L.t("\(due) tiles to re-glaze", "\(due) karo tekrar bekliyor"))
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
                    Text(L.t("Unit \(next.unit) · session \(next.index + 1) of 3", "Ünite \(next.unit) · oturum \(next.index + 1) / 3"))
                        .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.ink2)
                    Spacer()
                    Text(L.t("This week \(min(model.progress.sessionsThisWeek(), 3))/3", "Bu hafta \(min(model.progress.sessionsThisWeek(), 3))/3"))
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
                Button(open ? L.t("Start session", "Oturumu başlat") : L.t("Open Pashmak Plus", "Pashmak Plus'ı aç")) {
                    if open { running = next } else { paywall = true }
                }
                .buttonStyle(PrimaryButtonStyle())
                if !open {
                    Text(L.t("Units 1 and 2 are free. Plus opens units 3 to 8.", "Ünite 1 ve 2 ücretsiz. Plus, ünite 3–8'i açar."))
                        .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
            }
            .card()
        } else {
            VStack(spacing: 10) {
                Mascot(size: 72, happy: true)
                Text(L.t("All 32 letters are set.", "32 harfin hepsi yerinde."))
                    .font(Face.display(26)).foregroundStyle(Palette.ink)
                Text(L.t("Keep re-glazing to keep them bright.", "Parlak kalmaları için tekrar etmeye devam et."))
                    .font(Face.ui(15, weight: .regular)).foregroundStyle(Palette.ink2)
            }
            .frame(maxWidth: .infinity)
            .card()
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
                    Text(L.isTurkish ? word.meaningTR : word.meaning)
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
