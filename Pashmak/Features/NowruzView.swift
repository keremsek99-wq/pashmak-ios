import SwiftUI
import PashmakKit

/// The free Nowruz page: one letter, the seven S's of the Haft-sin table, the greetings and a card to share.
struct NowruzView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var speaker: Speaker
    @Environment(\.dismiss) private var dismiss
    @State private var card: Image?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    letterCard
                    VStack(spacing: 10) {
                        ForEach(Nowruz.haftSin) { word in row(word) }
                    }
                    greetingCard(Nowruz.newYear)
                    if let card {
                        ShareLink(item: card, preview: SharePreview(L.t("Nowruz mobārak", "Nevruz kutlu olsun"), image: card)) {
                            Label(L.t("Send a Nowruz card", "Nevruz kartı gönder"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    Text(L.t("Every letter here comes back in the course: س is in unit 4.",
                             "Buradaki her harf kursta da var: س 4. ünitede."))
                        .font(Face.ui(13, weight: .regular))
                        .foregroundStyle(Palette.ink2)
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 20)
            }
            .background(Palette.background.ignoresSafeArea())
            .navigationTitle("Nowruz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.t("Done", "Bitti")) { dismiss() }
                }
            }
        }
        .onAppear {
            Analytics.signal("nowruz_view")
            render()
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Text(Nowruz.greeting.text)
                .font(Face.persian(54, weight: 700))
                .foregroundStyle(Palette.ink)
            Text(Pronunciation.of(Nowruz.greeting.text) ?? "")
                .font(Face.ui(18, weight: .semibold))
                .foregroundStyle(Palette.turquoise)
            Text(L.t("Persian New Year begins at the spring equinox. Families set a table of seven things whose names start with the same letter.",
                     "Fars yeni yılı bahar ekinoksunda başlar. Aileler adı aynı harfle başlayan yedi şeyden bir sofra kurar."))
                .font(Face.ui(16, weight: .regular))
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
            HearButton(text: Nowruz.greeting.text)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    private var letterCard: some View {
        HStack(spacing: 16) {
            TileView(glyph: String(Nowruz.letter), size: 76, state: .fresh)
            VStack(alignment: .leading, spacing: 4) {
                Text(L.t("Haft-sin: the seven S's", "Heft-sin: yedi S"))
                    .font(Face.display(24)).foregroundStyle(Palette.ink)
                Text(L.t("All seven start with sin, the letter s. Its teeth are the three bumps on the right.",
                         "Yedisi de sin harfiyle, yani s ile başlar. Sağdaki üç diş bu harfin kendisi."))
                    .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func row(_ word: Word) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L.isTurkish ? word.meaningTR : word.meaning)
                    .font(Face.ui(15, weight: .semibold)).foregroundStyle(Palette.ink)
                Text(Pronunciation.of(word.text) ?? "")
                    .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.turquoise)
                if L.isTurkish, let turkish = word.turkish {
                    Text("Türkçede: \(turkish)").font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
            }
            Spacer()
            Text(word.text)
                .font(Face.persian(30, weight: 700))
                .foregroundStyle(Palette.ink)
                .accessibilityLabel(Pronunciation.of(word.text) ?? word.text)
            if speaker.hasClip(for: word.text) {
                Button { speaker.say(word.text) } label: {
                    Image(systemName: "speaker.wave.2.fill").foregroundStyle(Palette.turquoise).frame(width: 44, height: 44)
                }
                .accessibilityLabel(L.t("Hear it", "Dinle"))
            }
        }
        .card(padding: 14)
    }

    private func greetingCard(_ line: Line) -> some View {
        VStack(spacing: 6) {
            Text(L.t("Say it to someone", "Birine söyle"))
                .font(Face.ui(13, weight: .semibold)).foregroundStyle(Palette.ink2)
            Text(line.text).font(Face.persian(34, weight: 700)).foregroundStyle(Palette.ink)
            Text(Pronunciation.of(line.text) ?? "").font(Face.ui(16, weight: .semibold)).foregroundStyle(Palette.turquoise)
            Text(L.isTurkish ? line.meaningTR : line.meaning).font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
            HearButton(text: line.text)
        }
        .frame(maxWidth: .infinity)
        .card()
    }

    private func render() {
        let renderer = ImageRenderer(content: NowruzCard(name: model.progress.nameInPersian)
            .frame(width: 360)
            .environment(\.colorScheme, .light))
        renderer.scale = 3
        if let image = renderer.uiImage { card = Image(uiImage: image) }
    }
}

/// The shareable greeting, always in light colors.
struct NowruzCard: View {
    var name: String

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                ForEach(Array(Nowruz.haftSin.prefix(4).enumerated()), id: \.offset) { _, word in
                    Text(word.text)
                        .font(Face.persian(16, weight: 600))
                        .foregroundStyle(Color(hex: 0xFFFDF8))
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color(hex: 0x1E3A6E)))
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            Text(Nowruz.greeting.text)
                .font(Face.persian(58, weight: 700))
                .foregroundStyle(Color(hex: 0x13254A))
            Text("nowruz mobārak · Happy Nowruz")
                .font(Face.ui(15, weight: .semibold))
                .foregroundStyle(Color(hex: 0x176B6B))
            if !name.isEmpty {
                Text("— \(name)")
                    .font(Face.persian(26, weight: 600))
                    .foregroundStyle(Color(hex: 0x13254A))
            }
            HStack(spacing: 6) {
                Mascot(size: 26, happy: true)
                Text("Pashmak").font(Face.display(16)).foregroundStyle(Color(hex: 0x13254A))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color(hex: 0xF2F0EA)))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color(hex: 0xE0A526), lineWidth: 3))
    }
}
