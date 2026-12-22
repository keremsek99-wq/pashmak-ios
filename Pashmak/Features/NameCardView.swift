import SwiftUI
import PashmakKit

/// "Your name in Persian": a suggested spelling the learner can change, broken into tiles, shared as an image.
struct NameCardView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var latin = ""
    @State private var persian = ""
    @State private var editedByHand = false
    @State private var rendered: Image?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    card
                        .padding(.top, 8)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L.t("Your name", "Adın"))
                            .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.ink2)
                        TextField(L.t("Type your name", "Adını yaz"), text: $latin)
                            .textContentType(.givenName)
                            .autocorrectionDisabled()
                            .font(Face.ui(18, weight: .medium))
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surface))
                            .onChange(of: latin) { _, value in
                                if !editedByHand { persian = NameSpelling.persian(for: value) }
                            }
                        Text(L.t("Spelling in Persian", "Farsça yazılışı"))
                            .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.ink2)
                            .padding(.top, 6)
                        TextField("", text: $persian)
                            .font(Face.persian(24, weight: 600))
                            .multilineTextAlignment(.leading)
                            .environment(\.layoutDirection, .rightToLeft)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surface))
                            .onChange(of: persian) { _, value in
                                editedByHand = value != NameSpelling.persian(for: latin)
                            }
                        Text(L.t("Names often have more than one accepted spelling. This one goes by sound; change it if your family writes it differently.",
                                 "İsimlerin çoğu zaman birden çok yazılışı vardır. Bu öneri sese göre; ailen farklı yazıyorsa değiştir."))
                            .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                    }
                    if let rendered {
                        ShareLink(item: rendered, preview: SharePreview(L.t("My name in Persian", "Adım Farsça"), image: rendered)) {
                            Label(L.t("Share the card", "Kartı paylaş"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(20)
            }
            .background(Palette.background.ignoresSafeArea())
            .navigationTitle(L.t("Your name in Persian", "Adın Farsça"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.t("Done", "Bitti")) {
                        save()
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            latin = model.progress.name
            persian = model.progress.nameInPersian.isEmpty ? NameSpelling.persian(for: latin) : model.progress.nameInPersian
            editedByHand = !model.progress.nameInPersian.isEmpty && model.progress.nameInPersian != NameSpelling.persian(for: latin)
            render()
        }
        .onChange(of: persian) { _, _ in render() }
        .onChange(of: latin) { _, _ in render() }
        .onDisappear { save() }
    }

    private var card: some View {
        NameCard(latin: latin, persian: persian)
    }

    private func save() {
        var updated = model.progress
        updated.name = latin.trimmingCharacters(in: .whitespaces)
        updated.nameInPersian = persian.trimmingCharacters(in: .whitespaces)
        if updated != model.progress {
            if updated.nameInPersian != model.progress.nameInPersian && !updated.nameInPersian.isEmpty {
                Analytics.signal("name_card_made")
            }
            model.progress = updated
        }
    }

    private func render() {
        guard !persian.trimmingCharacters(in: .whitespaces).isEmpty else { rendered = nil; return }
        let renderer = ImageRenderer(content: NameCard(latin: latin, persian: persian).frame(width: 360).environment(\.colorScheme, .light))
        renderer.scale = 3
        if let image = renderer.uiImage {
            rendered = Image(uiImage: image)
        }
    }
}

/// The shareable card itself. Always drawn in light colors so the shared image looks the same everywhere.
struct NameCard: View {
    var latin: String
    var persian: String

    private var letterCount: Int { Script.letterChars(of: persian).count }

    var body: some View {
        VStack(spacing: 14) {
            Text(L.t("MY NAME IN PERSIAN", "ADIM FARSÇA"))
                .font(Face.ui(12, weight: .heavy))
                .tracking(1.5)
                .foregroundStyle(Color(hex: 0x4A5470))
            Text(persian.isEmpty ? "…" : persian)
                .font(Face.persian(64, weight: 700))
                .foregroundStyle(Color(hex: 0x13254A))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.4)
            Text(latin)
                .font(Face.display(24))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: 0x13254A))
            if letterCount > 0 && letterCount <= 10 {
                // Export has 312 pt. A 320 pt preview has 232 pt, including
                // up to ten 6 pt gaps after non-joining letters.
                ViewThatFits(in: .horizontal) {
                    WordTilesView(word: persian, size: 40)
                    WordTilesView(word: persian, size: 32)
                    WordTilesView(word: persian, size: 28)
                    WordTilesView(word: persian, size: 24)
                    WordTilesView(word: persian, size: 20)
                    WordTilesView(word: persian, size: 17)
                }
                Text(L.t("\(letterCount) letters, read right to left", "\(letterCount) harf, sağdan sola okunur",
                    de: "\(letterCount) Buchstaben, von rechts nach links gelesen",
                    ru: "\(Localized.russianCount(letterCount, "буква", "буквы", "букв")), читается справа налево",
                    es: "\(letterCount) letras, se lee de derecha a izquierda",
                    fr: "\(letterCount) lettres, à lire de droite à gauche"))
                    .font(Face.ui(13, weight: .medium))
                    .foregroundStyle(Color(hex: 0x4A5470))
            }
            HStack(spacing: 6) {
                Mascot(size: 26)
                Text("Pashmak").font(Face.display(16)).foregroundStyle(Color(hex: 0x13254A))
                Text(L.t("· learn to read Persian", "· Farsça okumayı öğren"))
                    .font(Face.ui(13, weight: .regular))
                    .foregroundStyle(Color(hex: 0x4A5470))
            }
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color(hex: 0xF2F0EA)))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color(hex: 0x1F8A8A), lineWidth: 3))
    }
}
