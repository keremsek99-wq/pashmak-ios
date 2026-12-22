import SwiftUI
import PashmakKit

/// A short, voluntary round in the existing reading archive. No playback on open.
struct ListeningRoundView: View {
    var onClose: () -> Void
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var speaker: Speaker
    @State private var cards: [ListeningCard] = []
    @State private var loaded = false
    @State private var index = 0
    @State private var choices: [Bool] = []
    @State private var playing = false
    @State private var heard = false
    @State private var failedPlayback = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                CloseButton(action: onClose)
                if !cards.isEmpty {
                    StepBar(done: choices.count, total: cards.count)
                } else {
                    Spacer()
                }
                Text(L.t("Listen and choose", "Dinle ve seç"))
                    .font(Face.ui(13, weight: .semibold)).foregroundStyle(Palette.ink2)
            }
            .padding(.top, 4)
            if cards.indices.contains(index) {
                exercise(cards[index], position: index)
                    .id(index)
            } else if loaded {
                summary
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            guard !loaded else { return }
            cards = model.progress.listeningRound { speaker.hasClip(for: $0) }
            loaded = true
        }
        .onDisappear { speaker.stopClip() }
    }

    @ViewBuilder private func exercise(_ card: ListeningCard, position: Int) -> some View {
        let answered = choices.indices.contains(position)
        VStack(spacing: 16) {
            if answered {
                let right = choices[position]
                Text(right ? L.t("That's right.", "Doğru.") : L.t("You heard this word.", "Duyduğun kelime buydu."))
                    .font(Face.display(26))
                readingNote(card.target.text, latin: Pronunciation.of(card.target.text),
                            meaning: L.t(card.target.meaning, card.target.meaningTR))
                    .frame(maxWidth: .infinity)
                    .card()
                HearButton(text: card.target.text, title: L.t("Listen again", "Tekrar dinle"))
                if let example = model.progress.listeningExample(for: card.target) {
                    readingNote(example.text, latin: example.latin, meaning: L.t(example.meaning, example.meaningTR))
                }
            } else {
                Text(L.t("What does the word mean?", "Duyduğun kelime ne demek?"))
                    .font(Face.display(26))
                Button {
                    guard position == index, choices.count == position, !playing else { return }
                    playing = true
                    failedPlayback = false
                    speaker.playClip(card.target.text) { success in
                        guard index == position, choices.count == position else { return }
                        playing = false
                        heard = success
                        failedPlayback = !success
                    }
                } label: {
                    let title = heard ? L.t("Listen again", "Tekrar dinle") : L.t("Listen", "Dinle")
                    Label(playing ? L.t("Playing…", "Çalıyor…") : title, systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(playing)
                if failedPlayback {
                    Text(L.t("Couldn't play the clip. Try again.", "Ses açılamadı. Tekrar dene."))
                        .font(Face.ui(15, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                // Reserve both rows. A second tap on Listen must not hit a choice.
                ForEach(card.options) { option in
                    Button(L.t(option.meaning, option.meaningTR)) {
                        guard position == index, heard, !playing, choices.count == position else { return }
                        guard model.answerListening(card, choice: option) else { onClose(); return }
                        choices.append(card.target == option)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(!heard || playing)
                    .opacity(heard ? 1 : 0)
                    .accessibilityHidden(!heard)
                }
            }
        }
        .foregroundStyle(Palette.ink)
        .multilineTextAlignment(.center)
        .padding(.top, 20)
        .lessonViewport(alignment: .center)
        if answered {
            Button(position + 1 == cards.count ? L.t("Done", "Bitti") : L.t("Next", "İleri")) {
                guard index == position, choices.count == position + 1 else { return }
                speaker.stopClip()
                heard = false
                failedPlayback = false
                index += 1
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    @ViewBuilder private var summary: some View {
        let delayed = model.progress.delayedListening
        let hits = choices.filter { $0 }.count
        VStack(spacing: 18) {
            Mascot(size: 96, happy: true)
            if cards.isEmpty {
                Text(L.t("No words due to listen to yet.", "Şu an dinleme sırası gelen kelime yok."))
                    .font(Face.display(26)).foregroundStyle(Palette.ink)
            } else {
                Text(L.t("First choice · \(hits)/\(choices.count)", "İlk seçim · \(hits)/\(choices.count)",
                    de: "Erste Wahl · \(hits)/\(choices.count)",
                    ru: "С первой попытки · \(hits)/\(choices.count)",
                    es: "Primera elección · \(hits)/\(choices.count)",
                    fr: "Premier choix · \(hits)/\(choices.count)"))
                    .font(Face.display(32)).foregroundStyle(Palette.ink)
            }
            if delayed.total > 0 {
                Text(L.t("After 7+ days, you recognized \(delayed.correct) of \(delayed.total) words on your first choice.", "En az 7 gün sonra tekrar dinlediğin \(delayed.total) kelimenin \(delayed.correct) tanesini ilk seçimde bildin.",
                    de: "Nach mindestens 7 Tagen hast du \(delayed.correct) von \(delayed.total) Wörtern beim ersten Versuch erkannt.",
                    ru: "Спустя 7 и более дней вы узнали с первой попытки \(delayed.correct) из \(delayed.total) слов.",
                    es: "Después de 7 días o más, reconociste \(delayed.correct) de \(delayed.total) palabras a la primera.",
                    fr: "Après 7 jours ou plus, tu as reconnu \(delayed.correct) mots sur \(delayed.total) du premier coup."))
                    .font(Face.ui(16, weight: .medium)).foregroundStyle(Palette.ink2)
            } else {
                Text(L.t("Words you missed can return after a day. Correct answers come back after a week.",
                         "Kaçırdığın kelimeler bir gün, doğru bildiklerin bir hafta sonra yeniden sorulabilir."))
                    .font(Face.ui(16, weight: .regular)).foregroundStyle(Palette.ink2)
            }
        }
        .multilineTextAlignment(.center)
        .lessonViewport(alignment: .center)
        Button(L.t("Back to the courtyard", "Avluya dön"), action: onClose)
            .buttonStyle(PrimaryButtonStyle())
    }
}
