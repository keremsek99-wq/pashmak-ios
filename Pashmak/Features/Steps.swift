import SwiftUI
import PashmakKit

/// Keep the existing spacing and actions. Only the exercise scrolls when
/// its full height cannot fit between the session bar and the controls.
extension View {
    func lessonViewport(alignment: Alignment = .top) -> some View {
        GeometryReader { viewport in
            ScrollView {
                self.frame(maxWidth: .infinity, minHeight: viewport.size.height, alignment: alignment)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// A compact column may be narrower than the design tile. Measure the
/// column, never the screen, so the four-column grid and pick order stay put.
private struct ChoiceTile: View {
    var char: Character
    var size: CGFloat
    var state: TileState

    var body: some View {
        GeometryReader { column in
            TileView(glyph: String(char), size: min(size, column.size.width), state: state)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: size)
        .frame(height: size)
    }
}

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
            letterContent.lessonViewport()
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

    private var letterContent: some View {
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
            Text(L.t("Sounds like “\(letter?.sound ?? "")”", "Sesi: “\(letter?.sound ?? "")”",
                de: "Klingt wie „\(letter?.sound ?? "")“",
                ru: "Звучит как «\(letter?.sound ?? "")»",
                es: "Suena como «\(letter?.sound ?? "")»",
                fr: "Se prononce « \(letter?.sound ?? "") »"))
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
            parts.append(L.t("Same shape as \(others); only the dots tell them apart.", "\(others) ile aynı gövde; farkı yalnızca noktalar.",
                de: "Gleiche Form wie \(others); nur die Punkte unterscheiden sie.",
                ru: "Та же форма, что у \(others); различаются только точками.",
                es: "Misma forma que \(others); solo los puntos las distinguen.",
                fr: "Même forme que \(others) ; seuls les points les distinguent."))
        }
        if letter?.persianOnly == true {
            parts.append(L.t("Arabic has no \(char).", "Arapçada \(char) yok.",
                de: "Im Arabischen gibt es kein \(char).",
                ru: "В арабском нет \(char).",
                es: "El árabe no tiene \(char).",
                fr: "L’arabe n’a pas de \(char)."))
        }
        if let same = letter?.soundsLike {
            parts.append(L.t("In Persian it sounds the same as \(same).", "Farsçada \(same) ile aynı okunur.",
                de: "Im Persischen klingt es genau wie \(same).",
                ru: "В персидском звучит так же, как \(same).",
                es: "En persa suena igual que \(same).",
                fr: "En persan, il se prononce comme \(same)."))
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
            Text(L.t("Find \(Script.letter(target)?.name ?? "")", "\(Script.letter(target)?.name ?? "") hangisi?",
                de: "Finde \(Script.letter(target)?.name ?? "")",
                ru: "Найдите \(Script.letter(target)?.name ?? "")",
                es: "Encuentra \(Script.letter(target)?.name ?? "")",
                fr: "Trouve \(Script.letter(target)?.name ?? "")"))
                .font(Face.display(32))
                .foregroundStyle(Palette.ink)
            Text(L.t("The sound “\(Script.letter(target)?.sound ?? "")”", "“\(Script.letter(target)?.sound ?? "")” sesi",
                de: "Der Laut „\(Script.letter(target)?.sound ?? "")“",
                ru: "Звук «\(Script.letter(target)?.sound ?? "")»",
                es: "El sonido «\(Script.letter(target)?.sound ?? "")»",
                fr: "Le son « \(Script.letter(target)?.sound ?? "") »"))
                .font(Face.ui(16, weight: .medium))
                .foregroundStyle(Palette.ink2)
            HStack(spacing: 16) {
                ForEach(options, id: \.self) { char in
                    Button {
                        tap(char)
                    } label: {
                        ChoiceTile(char: char, size: 92,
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
        .lessonViewport(alignment: .center)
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
            onDone(misses == 0)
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
    @State private var confirmed = false
    private var firstWord: Bool { word.text == Curriculum.firstWord.text && known.count == 2 }

    struct PoolTile: Identifiable, Hashable {
        let id: Int
        let char: Character
        var used = false
    }

    private var letters: [Character] { Script.letterChars(of: word.text) }
    private var done: Bool { placed >= letters.count }

    var body: some View {
        VStack(spacing: 18) {
            wordContent.lessonViewport()
            if done {
                Button(L.t("Next", "İleri")) {
                    guard !confirmed else { return }
                    confirmed = true
                    onDone()
                    if firstWord {
                        Analytics.signal("first_word_build", ["unassisted": hint ? "no" : "yes"])
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(pool) { tile in
                        Button {
                            tap(tile)
                        } label: {
                            ChoiceTile(char: tile.char, size: 64, state: tile.used ? .locked : .learned)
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
            if !firstWord { speaker.say(word.text) }
        }
    }

    private var wordContent: some View {
        VStack(spacing: 18) {
            Text(L.t("Build the word", "Kelimeyi kur"))
                .font(Face.display(30))
                .foregroundStyle(Palette.ink)
                .padding(.top, 20)
            VStack(spacing: 4) {
                Text(L.t(word.meaning, word.meaningTR))
                    .font(Face.ui(18, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if (!firstWord || done), let latin = Pronunciation.of(word.text) {
                    Text(latin).font(Face.ui(16, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                if !firstWord || done { HearButton(text: word.text) }
            }
            FittedWordTiles(word: word.text, size: 52, revealed: placed)
                .shake(shake)
                .animation(Motion.pick(Motion.join, reduce: reduceMotion), value: placed)
            if hint || done {
                Text(word.text)
                    .font(Face.persian(40, weight: 700))
                    .foregroundStyle(done ? Palette.ink : Palette.ink2.opacity(0.6))
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .transition(.opacity)
            }
            Label(L.t("Start on the right", "Sağdan başla"), systemImage: "arrow.left")
                .font(Face.ui(14, weight: .medium))
                .foregroundStyle(Palette.ink2)
                .opacity(placed == 0 ? 1 : 0)
            Spacer()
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

/// Read a word: try it silently, then Show sound. The two forms stack at accessibility sizes.
struct ReadWordStep: View {
    var word: Word
    var unit: Int
    var known: Set<Character>
    var isReview: Bool
    var position: (Int, Int)
    var startRevealed = false
    var closingReview = false
    var example: PracticePhrase? = nil
    var onDone: (_ gotIt: Bool) -> Void

    @EnvironmentObject private var speaker: Speaker
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var revealed = false

    private var formLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private var written: String {
        switch VowelMarks.policy(forUnit: unit) {
        case .always, .firstSight: return (isReview || closingReview) ? word.text : (word.vocalized ?? word.text)
        case .hintOnly: return word.text
        }
    }

    private var spoken: String? { word.spokenShown(knowing: known) }

    var body: some View {
        VStack(spacing: 16) {
            readingContent.lessonViewport()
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
                    if let spoken, speaker.hasClip(for: spoken) {
                        speaker.say(spoken)
                    } else {
                        speaker.say(word.text)
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .onAppear { if startRevealed { revealed = true } }
    }

    private var readingContent: some View {
        VStack(spacing: 16) {
            Text(isReview ? L.t("Re-glaze", "Tekrar") : L.t("Word \(position.0) of \(position.1)", "Kelime \(position.0) / \(position.1)",
                de: "Wort \(position.0) von \(position.1)",
                ru: "Слово \(position.0) из \(position.1)",
                es: "Palabra \(position.0) de \(position.1)",
                fr: "Mot \(position.0) sur \(position.1)"))
                .font(Face.ui(13, weight: .semibold))
                .foregroundStyle(Palette.ink2)
                .padding(.top, 20)
            Text(revealed ? (L.t(word.meaning, word.meaningTR)) :
                 ((isReview || closingReview) ? L.t("Read it in your head first.", "Önce içinden oku.") : ReadingCues.word(word.text, unit: unit)))
                .font(Face.display(26))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
            if revealed, let spoken {
                formLayout {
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
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
                    .padding(.vertical, 8)
            }
            FittedWordTiles(word: word.text, size: 44)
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
                    if let example {
                        readingNote(example.text, latin: example.latin, meaning: L.t(example.meaning, example.meaningTR))
                    }
                }
                .transition(.opacity)
            }
            Spacer()
        }
    }

    private func formCard(_ title: String, _ text: String, _ detail: String) -> some View {
        VStack(spacing: 6) {
            Text(title).font(Face.ui(11, weight: .heavy)).foregroundStyle(Palette.ink2)
            Text(text).font(Face.persian(40, weight: 700)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
            Text(detail).font(Face.ui(12, weight: .regular)).foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .card(padding: 14)
    }

    private func spokenNote(_ spoken: String) -> String {
        if word.text.contains("ان") && spoken.contains("ون") {
            return L.t("In Tehran speech, ā before n often turns into u.", "Tahran konuşmasında n'den önceki ā çoğu zaman u olur.")
        }
        return L.t("Books write \(word.text); in Tehran people say \(spoken).", "Kitaplar \(word.text) yazar; Tahran'da insanlar \(spoken) der.",
            de: "In Büchern steht \(word.text); in Teheran sagt man \(spoken).",
            ru: "В книгах пишут \(word.text); в Тегеране говорят \(spoken).",
            es: "Los libros escriben \(word.text); en Teherán se dice \(spoken).",
            fr: "Les livres écrivent \(word.text) ; à Téhéran, on dit \(spoken).")
    }
}

/// A fragment or a familiar example in the existing explanation area.
func readingNote(_ text: String, latin: String? = nil, meaning: String) -> some View {
    VStack(spacing: 3) {
        Text(text)
            .font(Face.persian(23, weight: 600))
            .foregroundStyle(Palette.ink)
            .environment(\.layoutDirection, .rightToLeft)
        if let latin {
            Text(latin)
                .font(Face.ui(14, weight: .medium))
                .foregroundStyle(Palette.turquoise)
        }
        Text(meaning)
            .font(Face.ui(14, weight: .regular))
            .foregroundStyle(Palette.ink2)
    }
    .multilineTextAlignment(.center)
    .fixedSize(horizontal: false, vertical: true)
    .padding(.top, 4)
}

/// Same surface for unit endings, the short preview and post-course readings.
/// Keep the action reachable when translations wrap or the learner uses large type.
struct LineStep: View {
    var line: Line
    var known: Set<Character>
    var startRevealed = false
    var heading: String? = nil
    var prompt: String? = nil
    var latin: String? = nil
    var spokenLatin: String? = nil
    var focus: ReadingFocus? = nil
    var reply: ReadingReply? = nil
    var onDone: () -> Void

    @EnvironmentObject private var speaker: Speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false

    @State private var playbackOwner = UUID()
    @State private var voice = ReadingVoice()

    private var audio: ReadingAudio {
        ReadingAudio(line) { speaker.hasClip(for: $0) }
    }

    private func play(_ text: String) {
        let paired = spokenLatin != nil && audio.canCompare
        let alternate = paired ? voice.useAlternate(for: text) : nil
        speaker.say(text, owner: playbackOwner, alternate: alternate)
    }

    @ViewBuilder private var playbackControls: some View {
        let clips = audio
        if spokenLatin != nil, let written = clips.written, let spoken = clips.spoken {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { formButtons(written, spoken) }
                    .fixedSize(horizontal: true, vertical: false)
                VStack(spacing: 0) { formButtons(written, spoken) }
            }
        } else if let text = clips.preferred {
            HearButton(text: text, onPlay: { play(text) })
        }
    }

    @ViewBuilder private func formButtons(_ written: String, _ spoken: String) -> some View {
        HearButton(text: written, title: L.t("Written", "Yazı"), onPlay: { play(written) })
            .accessibilityLabel(Text(L.t("Hear the written form", "Yazı dilini dinle")))
        HearButton(text: spoken, title: L.t("Spoken", "Konuşma"), onPlay: { play(spoken) })
            .accessibilityLabel(Text(L.t("Hear the spoken form", "Konuşma dilini dinle")))
    }

    var body: some View {
        VStack(spacing: 12) {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(spacing: 18) {
                        Text(heading ?? L.t("Your line for this unit", "Bu ünitenin cümlesi"))
                            .font(Face.ui(13, weight: .semibold))
                            .foregroundStyle(Palette.ink2)
                            .padding(.top, 20)
                        Text(prompt ?? L.t("Every letter here is one you know.", "Buradaki her harfi biliyorsun."))
                            .font(Face.display(26))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.center)
                        Text(line.text)
                            .font(Face.persian(40, weight: 700))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.center)
                            .environment(\.layoutDirection, .rightToLeft)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .card()
                        if revealed {
                            VStack(spacing: 6) {
                                if let reading = latin ?? Pronunciation.of(line.text) {
                                    Text(reading).font(Face.ui(17, weight: .semibold)).foregroundStyle(Palette.turquoise)
                                }
                                Text(L.t(line.meaning, line.meaningTR))
                                    .font(Face.ui(17, weight: .medium)).foregroundStyle(Palette.ink)
                                if let source = line.source {
                                    Text("— \(source)").font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                                }
                                if let spoken = line.spoken {
                                    Text(L.t("In conversation", "Konuşmada")).font(Face.ui(13, weight: .semibold))
                                        .foregroundStyle(Palette.ink2).padding(.top, 6)
                                    Text(spoken).font(Face.persian(26, weight: 600)).foregroundStyle(Palette.ink)
                                        .environment(\.layoutDirection, .rightToLeft)
                                    if let reading = spokenLatin ?? Pronunciation.of(spoken) {
                                        Text(reading).font(Face.ui(15, weight: .regular)).foregroundStyle(Palette.ink2)
                                    }
                                }
                                playbackControls
                                if let reply {
                                    let sample = L.t("Sample reply · ", "Örnek yanıt · ")
                                    readingNote(reply.text, latin: reply.latin,
                                                meaning: sample + L.t(reply.meaning, reply.meaningTR))
                                        .id("reply")
                                } else if let focus {
                                    readingNote(focus.quote, meaning: L.t(focus.note, focus.noteTR))
                                }
                            }
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .id("meaning")
                            .transition(.opacity)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 6)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onChange(of: revealed) { _, visible in
                    if visible {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                            scroll.scrollTo(reply == nil ? "meaning" : "reply", anchor: .top)
                        }
                    }
                }
            }
            if revealed {
                Button(L.t("Done", "Bitti")) {
                    speaker.stopClip(ownedBy: playbackOwner)
                    onDone()
                }
                .buttonStyle(PrimaryButtonStyle())
            } else {
                let action = reply == nil ? L.t("Show meaning", "Anlamı göster") : L.t("Show a reply", "Örnek yanıtı gör")
                Button(action) {
                    withAnimation(Motion.pick(.easeInOut(duration: 0.25), reduce: reduceMotion)) { revealed = true }
                    if reply == nil, let text = audio.preferred { play(text) }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .onAppear {
            if startRevealed { revealed = true }
            #if DEBUG
            // Use the real session header and scroll area in simulator captures.
            if Demo.screen == "readingAudio" || Demo.screen == "readingAudioReply" { revealed = true }
            #endif
        }
        .onDisappear { speaker.stopClip(ownedBy: playbackOwner) }
    }
}

/// The original tile components and spacing at their designed size whenever they fit.
private struct FittedWordTiles: View {
    var word: String
    var size: CGFloat
    var revealed: Int? = nil

    var body: some View {
        GeometryReader { proxy in
            let tiles = Script.tiles(of: word)
            let spacing = CGFloat(tiles.filter { !$0.joinsNext }.count) * 6
            let width = max(1, proxy.size.width - spacing) / CGFloat(max(1, tiles.count))
            WordTilesView(word: word, size: min(width, size), revealed: revealed)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: size)
    }
}
