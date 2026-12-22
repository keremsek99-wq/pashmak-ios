import SwiftUI
import PashmakKit

/// Onboarding 1 and 2: two tiles, then the first real word, in under a minute.
struct FirstWordView: View {
    var startJoined = false
    var onDone: () -> Void
    @EnvironmentObject private var speaker: Speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var joined = false
    @State private var showWord = false

    var body: some View {
        VStack(spacing: 0) {
            introContent.lessonViewport(alignment: .center)
            Button(joined ? L.t("Continue", "Devam") : L.t("Drop the tiles in", "Karoları yerleştir")) {
                if joined {
                    Analytics.signal("first_word_read", ["source": "demo"])
                    onDone()
                } else {
                    Haptic.join()
                    withAnimation(Motion.pick(Motion.join, reduce: reduceMotion)) { joined = true }
                    withAnimation(Motion.pick(Motion.tileIn, reduce: reduceMotion).delay(reduceMotion ? 0 : 0.18)) { showWord = true }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .onAppear {
            if startJoined { joined = true; showWord = true }
        }
    }

    private var introContent: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)
            if joined {
                wordRead
            } else {
                firstTiles
            }
            Spacer(minLength: 12)
        }
    }

    private var firstTiles: some View {
        VStack(spacing: 18) {
            Mascot(size: 76)
            Text("Pashmak")
                .font(Face.display(40))
                .foregroundStyle(Palette.ink)
            Text(L.t("Read Persian in one minute.", "Bir dakikada Farsça oku."))
                .font(Face.ui(20, weight: .semibold))
                .foregroundStyle(Palette.ink)
            Text(L.t("Two letters. One word. Tap each tile to hear it.", "İki harf. Bir kelime. Duymak için karolara dokun."))
                .font(Face.ui(16, weight: .regular))
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
            HStack(spacing: 20) {
                // Right to left: ب first, on the right.
                letterButton("ا", sound: "ā")
                letterButton("ب", sound: "b")
            }
            .environment(\.layoutDirection, .leftToRight)
            .padding(.top, 8)
            Label(L.t("Persian reads right to left", "Farsça sağdan sola okunur"), systemImage: "arrow.left")
                .font(Face.ui(14, weight: .medium))
                .foregroundStyle(Palette.ink2)
        }
        .padding(.horizontal, 24)
        .transition(.opacity)
    }

    private func letterButton(_ char: Character, sound: String) -> some View {
        Button {
            Haptic.tap()
            speaker.sayName(of: char)
        } label: {
            TileView(glyph: String(char), caption: sound, size: 96, state: .fresh)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Script.letter(char)?.name ?? String(char))
        .accessibilityHint(L.t("Plays the letter", "Harfi çalar"))
    }

    private var wordRead: some View {
        VStack(spacing: 18) {
            WordTilesView(word: Curriculum.firstWord.text, size: 64)
            if showWord {
                Text(Curriculum.firstWord.text)
                    .font(Face.persian(64, weight: 700))
                    .foregroundStyle(Palette.ink)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                Text(L.t(Curriculum.firstWord.meaning, Curriculum.firstWord.meaningTR))
                    .font(Face.ui(18, weight: .semibold))
                    .foregroundStyle(Palette.ink2)
                HearButton(text: Curriculum.firstWord.text)
                Text(L.t("You just read your first Persian word.", "İlk Farsça kelimeni okudun."))
                    .font(Face.display(26))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                Text(L.t("Alef (ا) never joins on its left, so the word breaks into two pairs.",
                         "Elif (ا) solundaki harfe hiç bağlanmaz, bu yüzden kelime iki çifte ayrılır."))
                    .font(Face.ui(15, weight: .regular))
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 24)
        .transition(.opacity)
    }
}

/// Onboarding 3: the reason picks the first example words, never the letter order.
struct ReasonView: View {
    var onDone: (Reason) -> Void
    @State private var picked: Reason?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScrollViewReader { scroll in
                reasons.lessonViewport(alignment: .topLeading)
                    .onChange(of: picked) { _, reason in
                        if reason != nil { scroll.scrollTo("examples", anchor: .bottom) }
                    }
            }
            Button(L.t("Continue", "Devam")) {
                if let picked { onDone(picked) }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(picked == nil)
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 24)
        .animation(.easeInOut(duration: 0.2), value: picked)
    }

    private var reasons: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L.t("Who are you reading for?", "Kimin için okuyorsun?"))
                .font(Face.display(30))
                .foregroundStyle(Palette.ink)
                .padding(.top, 24)
            Text(L.t("We prioritise these words as you learn their letters.", "Harflerini öğrendikçe bu kelimelere öncelik veriyoruz."))
                .font(Face.ui(16, weight: .regular))
                .foregroundStyle(Palette.ink2)
            VStack(spacing: 10) {
                ForEach(Reason.allCases, id: \.self) { reason in
                    option(reason)
                }
            }
            .padding(.top, 4)
            if let picked {
                Text(examples(for: picked))
                    .font(Face.ui(15, weight: .regular))
                    .foregroundStyle(Palette.ink2)
                    .id("examples")
                    .transition(.opacity)
            }
            Spacer()
        }
    }

    private func option(_ reason: Reason) -> some View {
        let on = picked == reason
        return Button {
            Haptic.tap()
            picked = reason
        } label: {
            HStack {
                Text(reason.title)
                    .font(Face.ui(17, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                Spacer()
                Text(reason.persian)
                    .font(Face.persian(22))
                    .foregroundStyle(Palette.turquoise)
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 60)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.surface))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(on ? Palette.saffron : Palette.line, lineWidth: on ? 2.5 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func examples(for reason: Reason) -> String {
        let words = Curriculum.units.flatMap(\.words).filter { $0.tags.contains(reason) }.prefix(3).map(\.text)
        guard let first = reason.firstExampleUnit else { return "" }
        let head = L.t("From unit \(first) · ", "\(first). üniteden itibaren · ",
            de: "Ab Lektion \(first) · ",
            ru: "С раздела \(first) · ",
            es: "Desde la unidad \(first) · ",
            fr: "Dès l’unité \(first) · ")
        return head + words.joined(separator: "، ") + ". " + L.t("You can change this any time.", "Bunu istediğin zaman değiştirebilirsin.")
    }
}

extension Reason {
    var title: String {
        switch self {
        case .family: return L.t("My family", "Ailem")
        case .partner: return L.t("My partner", "Sevgilim / eşim")
        case .travel: return L.t("A trip", "Bir seyahat")
        case .poetry: return L.t("Poetry and culture", "Şiir ve kültür")
        }
    }

    var persian: String {
        switch self {
        case .family: return "خانواده"
        case .partner: return "همسر"
        case .travel: return "سفر"
        case .poetry: return "شعر"
        }
    }
}
