import SwiftUI
import PashmakKit

/// Meet a letter: name, sound, its forms, and what sets it apart from look-alikes.
struct MeetLetterStep: View {
    var char: Character
    var known: Set<Character>
    var onNext: () -> Void

    @EnvironmentObject private var speaker: Speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shownForms = 0

    private var letter: Letter? { Script.letter(char) }

    var body: some View {
        VStack(spacing: 16) {
            if letter?.persianOnly == true {
                Text(L.t("Persian-only letter", "Yalnızca Farsçada"))
                    .font(Face.ui(12, weight: .heavy))
                    .foregroundStyle(Palette.primaryText)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(Palette.saffron))
                    .padding(.top, 16)
            }
            Text(letter?.name ?? "")
                .font(Face.display(34))
                .foregroundStyle(Palette.ink)
                .padding(.top, letter?.persianOnly == true ? 0 : 16)
            Text(L.t("Sounds like “\(letter?.sound ?? "")”", "Sesi: “\(letter?.sound ?? "")”"))
                .font(Face.ui(16, weight: .medium))
                .foregroundStyle(Palette.ink2)
            if speaker.hasName(of: char) {
                Button {
                    speaker.sayName(of: char)
                } label: {
                    Label(L.t("Hear it", "Dinle"), systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(QuietButtonStyle())
            }
            TileView(glyph: String(char), size: 120, state: .fresh)
            HStack(spacing: 10) {
                let forms = Script.forms(of: char)
                ForEach(Array(forms.enumerated().reversed()), id: \.offset) { i, form in
                    TileView(glyph: Script.glyph(char, form: form), caption: label(form), size: 64,
                             state: i < shownForms ? .learned : .locked)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            Text(note)
                .font(Face.ui(15, weight: .regular))
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(L.t("Next", "İleri"), action: onNext)
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .onAppear {
            speaker.sayName(of: char)
            let count = Script.forms(of: char).count
            for i in 0..<count {
                // The kit's tile intro: one face every 320 ms, 60 ms apart.
                let delay = reduceMotion ? 0 : 0.2 + Double(i) * 0.38
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(Motion.pick(Motion.tileIn, reduce: reduceMotion)) { shownForms = max(shownForms, i + 1) }
                }
            }
        }
    }

    private func label(_ form: LetterForm) -> String {
        switch form {
        case .isolated: return L.t("Alone", "Tek")
        case .initial: return L.t("Start", "Baş")
        case .medial: return L.t("Middle", "Orta")
        case .final: return L.t("End", "Son")
        }
    }

    private var note: String {
        var parts: [String] = []
        let family = Script.shapeFamily(of: char).filter { $0 != char && known.contains($0) }
        if !family.isEmpty {
            let others = family.map(String.init).joined(separator: " ")
            parts.append(L.t("Same shape as \(others); only the dots tell them apart.", "\(others) ile aynı gövde; farkı yalnızca noktalar."))
        }
        if letter?.persianOnly == true {
            parts.append(L.t("Arabic has no \(char).", "Arapçada \(char) yok."))
        }
        if let same = letter?.soundsLike {
            parts.append(L.t("In Persian it sounds the same as \(same).", "Farsçada \(same) ile aynı okunur."))
        }
        if Script.nonJoining.contains(char) {
            parts.append(L.t("It never joins the letter on its left, so it has only two forms.",
                             "Solundaki harfe hiç bağlanmaz, bu yüzden yalnızca iki biçimi var."))
        }
        if parts.isEmpty {
            parts.append(L.t("It joins on both sides, so it has four forms.", "İki yana da bağlanır, bu yüzden dört biçimi var."))
        }
        return parts.joined(separator: " ")
    }
}

/// Find the letter among look-alikes and letters already learned. A wrong tap shakes; no red, no sound.
struct PickLetterStep: View {
    var target: Character
    var known: Set<Character>
    var onDone: (_ firstTry: Bool) -> Void

    @EnvironmentObject private var speaker: Speaker
    @State private var options: [Character] = []
    @State private var misses = 0
    @State private var shakes: [Character: Int] = [:]
    @State private var solved = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text(L.t("Find \(Script.letter(target)?.name ?? "")", "\(Script.letter(target)?.name ?? "") hangisi?"))
                .font(Face.display(32))
                .foregroundStyle(Palette.ink)
            Text(L.t("The sound “\(Script.letter(target)?.sound ?? "")”", "“\(Script.letter(target)?.sound ?? "")” sesi"))
                .font(Face.ui(16, weight: .medium))
                .foregroundStyle(Palette.ink2)
            HStack(spacing: 16) {
                ForEach(options, id: \.self) { char in
                    Button {
                        tap(char)
                    } label: {
                        TileView(glyph: String(char), size: 92,
                                 state: solved && char == target ? .fresh : (misses >= 2 && char == target ? .fresh : .learned))
                    }
                    .buttonStyle(.plain)
                    .shake(shakes[char] ?? 0)
                    .accessibilityLabel(Script.letter(char)?.name ?? String(char))
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
        .onAppear {
            if options.isEmpty { options = makeOptions() }
        }
    }

    private func makeOptions() -> [Character] {
        var pool = Script.shapeFamily(of: target).filter { $0 != target && known.contains($0) }
        let others = known.filter { $0 != target && !pool.contains($0) }.shuffled()
        pool.append(contentsOf: others)
        return ([target] + pool.prefix(2)).shuffled()
    }

    private func tap(_ char: Character) {
        guard !solved else { return }
        if char == target {
            solved = true
            Haptic.good()
            speaker.sayName(of: char)
            let firstTry = misses == 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { onDone(firstTry) }
        } else {
            misses += 1
            withAnimation(.linear(duration: 0.24)) { shakes[char, default: 0] += 1 }
        }
    }
}

/// Build a word from its letters, in reading order (right to left). Each correct tile joins the one before it.
struct BuildWordStep: View {
    var word: Word
    var known: Set<Character>
    var startPlaced = 0
    var onDone: () -> Void

    @EnvironmentObject private var speaker: Speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pool: [PoolTile] = []
    @State private var placed = 0
    @State private var shake = 0
    @State private var hint = false

    struct PoolTile: Identifiable, Hashable {
        let id: Int
        let char: Character
        var used = false
    }

    private var letters: [Character] { Script.letterChars(of: word.text) }
    private var done: Bool { placed >= letters.count }

    var body: some View {
        VStack(spacing: 18) {
            Text(L.t("Build the word", "Kelimeyi kur"))
                .font(Face.display(30))
                .foregroundStyle(Palette.ink)
                .padding(.top, 20)
            VStack(spacing: 4) {
                Text(L.isTurkish ? word.meaningTR : word.meaning)
                    .font(Face.ui(18, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if let latin = Pronunciation.of(word.text) {
                    Text(latin).font(Face.ui(16, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                HearButton(text: word.text)
            }
            WordTilesView(word: word.text, size: 52, revealed: placed)
                .shake(shake)
                .animation(Motion.pick(Motion.join, reduce: reduceMotion), value: placed)
            if hint || done {
                Text(word.text)
                    .font(Face.persian(40, weight: 700))
                    .foregroundStyle(done ? Palette.ink : Palette.ink2.opacity(0.6))
                    .transition(.opacity)
            }
            Label(L.t("Start on the right", "Sağdan başla"), systemImage: "arrow.left")
                .font(Face.ui(14, weight: .medium))
                .foregroundStyle(Palette.ink2)
                .opacity(placed == 0 ? 1 : 0)
            Spacer()
            if done {
                Button(L.t("Next", "İleri"), action: onDone)
                    .buttonStyle(PrimaryButtonStyle())
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(pool) { tile in
                        Button {
                            tap(tile)
                        } label: {
                            TileView(glyph: String(tile.char), size: 64, state: tile.used ? .locked : .learned)
                        }
                        .buttonStyle(.plain)
                        .disabled(tile.used)
                        .accessibilityLabel(Script.letter(tile.char)?.name ?? String(tile.char))
                    }
                }
                .environment(\.layoutDirection, .leftToRight)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .onAppear {
            if pool.isEmpty {
                pool = makePool()
                for char in letters.prefix(startPlaced) {
                    if let i = pool.firstIndex(where: { $0.char == char && !$0.used }) { pool[i].used = true; placed += 1 }
                }
            }
            speaker.say(word.text)
        }
    }

    private func makePool() -> [PoolTile] {
        var chars = letters
        let family = letters.flatMap { Script.shapeFamily(of: $0) }.filter { known.contains($0) && !letters.contains($0) }
        if let extra = family.first ?? known.filter({ !letters.contains($0) }).randomElement() {
            chars.append(extra)
        }
        return chars.shuffled().enumerated().map { PoolTile(id: $0.offset, char: $0.element) }
    }

    private func tap(_ tile: PoolTile) {
        guard !done, let i = pool.firstIndex(of: tile) else { return }
        if tile.char == letters[placed] {
            Haptic.join()
            pool[i].used = true
            placed += 1
            if done {
                Haptic.good()
                speaker.say(word.text)
            }
        } else {
            hint = true
            withAnimation(.linear(duration: 0.24)) { shake += 1 }
        }
    }
}

/// Read a word: try it silently, then Show sound. Written and spoken forms sit side by side where they differ.
struct ReadWordStep: View {
    var word: Word
    var unit: Int
    var known: Set<Character>
    var isReview: Bool
    var position: (Int, Int)
    var startRevealed = false
    var onDone: (_ gotIt: Bool) -> Void

    @EnvironmentObject private var speaker: Speaker
    @State private var revealed = false

    private var written: String {
        switch VowelMarks.policy(forUnit: unit) {
        case .always, .firstSight: return isReview ? word.text : (word.vocalized ?? word.text)
        case .hintOnly: return word.text
        }
    }

    private var spoken: String? { word.spokenShown(knowing: known) }

    var body: some View {
        VStack(spacing: 16) {
            Text(isReview ? L.t("Re-glaze", "Tekrar") : L.t("Word \(position.0) of \(position.1)", "Kelime \(position.0) / \(position.1)"))
                .font(Face.ui(13, weight: .semibold))
                .foregroundStyle(Palette.ink2)
                .padding(.top, 20)
            Text(revealed ? (L.isTurkish ? word.meaningTR : word.meaning) : L.t("Read it in your head first.", "Önce içinden oku."))
                .font(Face.display(26))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
            if revealed, let spoken {
                HStack(spacing: 12) {
                    formCard(L.t("SPOKEN", "KONUŞMA"), spoken, L.t("Tehran, family, chats", "Tahran, aile, sohbet"))
                    formCard(L.t("WRITTEN", "YAZI"), written, L.t("Books, signs, news", "Kitap, tabela, haber"))
                }
                .environment(\.layoutDirection, .leftToRight)
                Text(spokenNote(spoken))
                    .font(Face.ui(14, weight: .regular))
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
            } else {
                Text(written)
                    .font(Face.persian(72, weight: 700))
                    .foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding(.vertical, 8)
            }
            WordTilesView(word: word.text, size: 44)
            if revealed {
                VStack(spacing: 4) {
                    if let latin = Pronunciation.of(word.text) {
                        Text(spoken.flatMap(Pronunciation.of).map { "\(latin) · \($0)" } ?? latin)
                            .font(Face.ui(18, weight: .semibold))
                            .foregroundStyle(Palette.turquoise)
                    }
                    if L.isTurkish, let turkish = word.turkish {
                        Text("Türkçede: \(turkish)")
                            .font(Face.ui(14, weight: .regular))
                            .foregroundStyle(Palette.ink2)
                    }
                    HStack(spacing: 8) {
                        HearButton(text: word.text, title: spoken == nil ? L.t("Hear it", "Dinle") : L.t("Written", "Yazı"))
                        if let spoken { HearButton(text: spoken, title: L.t("Spoken", "Konuşma")) }
                    }
                }
                .transition(.opacity)
            }
            Spacer()
            if revealed {
                HStack(spacing: 12) {
                    Button(L.t("Not yet", "Henüz değil")) { onDone(false) }
                        .buttonStyle(SecondaryButtonStyle())
                    Button(L.t("Got it", "Bildim")) { onDone(true) }
                        .buttonStyle(PrimaryButtonStyle())
                }
            } else {
                Button(L.t("Show sound", "Okunuşu göster")) {
                    withAnimation(.easeInOut(duration: 0.25)) { revealed = true }
                    speaker.say(spoken ?? word.text)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .onAppear { if startRevealed { revealed = true } }
    }

    private func formCard(_ title: String, _ text: String, _ detail: String) -> some View {
        VStack(spacing: 6) {
            Text(title).font(Face.ui(11, weight: .heavy)).foregroundStyle(Palette.ink2)
            Text(text).font(Face.persian(40, weight: 700)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
            Text(detail).font(Face.ui(12, weight: .regular)).foregroundStyle(Palette.ink2)
        }
        .frame(maxWidth: .infinity)
        .card(padding: 14)
    }

    private func spokenNote(_ spoken: String) -> String {
        if word.text.contains("ان") && spoken.contains("ون") {
            return L.t("In Tehran speech, ā before n often turns into u.", "Tahran konuşmasında n'den önceki ā çoğu zaman u olur.")
        }
        return L.t("Books write \(word.text); in Tehran people say \(spoken).",
                   "Kitaplar \(word.text) yazar; Tahran'da insanlar \(spoken) der.")
    }
}

/// The unit's closing line: a real sentence, read with letters the learner now knows.
struct LineStep: View {
    var line: Line
    var known: Set<Character>
    var startRevealed = false
    var onDone: () -> Void

    @EnvironmentObject private var speaker: Speaker
    @State private var revealed = false

    var body: some View {
        VStack(spacing: 18) {
            Text(L.t("Your line for this unit", "Bu ünitenin cümlesi"))
                .font(Face.ui(13, weight: .semibold))
                .foregroundStyle(Palette.ink2)
                .padding(.top, 20)
            Text(L.t("Every letter here is one you know.", "Buradaki her harfi biliyorsun."))
                .font(Face.display(26))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
            Text(line.text)
                .font(Face.persian(40, weight: 700))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .environment(\.layoutDirection, .rightToLeft)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .card()
            if revealed {
                VStack(spacing: 6) {
                    if let latin = Pronunciation.of(line.text) {
                        Text(latin).font(Face.ui(17, weight: .semibold)).foregroundStyle(Palette.turquoise)
                            .multilineTextAlignment(.center)
                    }
                    Text(L.isTurkish ? line.meaningTR : line.meaning)
                        .font(Face.ui(17, weight: .medium)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                    if let source = line.source {
                        Text("— \(source)").font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                    }
                    if let spoken = line.spoken {
                        Text(L.t("In conversation:", "Konuşmada:")).font(Face.ui(13, weight: .semibold)).foregroundStyle(Palette.ink2)
                            .padding(.top, 6)
                        Text(spoken).font(Face.persian(26, weight: 600)).foregroundStyle(Palette.ink)
                        if let latin = Pronunciation.of(spoken) {
                            Text(latin).font(Face.ui(15, weight: .regular)).foregroundStyle(Palette.ink2)
                        }
                    }
                    HearButton(text: line.spoken ?? line.text)
                }
                .transition(.opacity)
            }
            Spacer()
            if revealed {
                Button(L.t("Done", "Bitti"), action: onDone).buttonStyle(PrimaryButtonStyle())
            } else {
                Button(L.t("Show sound", "Okunuşu göster")) {
                    withAnimation(.easeInOut(duration: 0.25)) { revealed = true }
                    speaker.say(line.spoken ?? line.text)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .onAppear { if startRevealed { revealed = true } }
    }
}
