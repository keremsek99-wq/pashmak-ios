import SwiftUI
import PashmakKit

/// Reuse the courtyard's session slot. One main action, with optional short texts
/// and a native menu for revisiting old messages, even after Plus expires.
struct CourtyardReadings: View {
    var progress: LearnerProgress
    var hasPlus: Bool
    var open: (ReadingPassage) -> Void
    @EnvironmentObject private var speaker: Speaker
    @State private var listening = false

    private var next: ReadingPassage? { progress.nextCoreReading ?? progress.nextExtraReading }
    private var history: [ReadingPassage] { progress.pastReadings }
    private var extras: [ReadingPassage] { progress.availableExtras }

    private func title(_ reading: ReadingPassage) -> String {
        ReadingCatalog.title(for: reading.set)
    }

    private func number(_ reading: ReadingPassage) -> String {
        if reading.session <= 3 {
            return L.t("Reading \(reading.session) / 3", "Okuma \(reading.session) / 3",
                de: "Lesetext \(reading.session) / 3",
                ru: "Текст \(reading.session) / 3",
                es: "Lectura \(reading.session) / 3",
                fr: "Lecture \(reading.session) / 3")
        }
        return L.t("Extra \(reading.session - 3) / 4", "Ek okuma \(reading.session - 3) / 4",
            de: "Zusatz \(reading.session - 3) / 4",
            ru: "Дополнительно \(reading.session - 3) / 4",
            es: "Extra \(reading.session - 3) / 4",
            fr: "Bonus \(reading.session - 3) / 4")
    }

    var body: some View {
        content.fullScreenCover(isPresented: $listening) {
            ListeningRoundView { listening = false }
        }
    }

    @ViewBuilder private var content: some View {
        if let passage = next {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text(L.t("Set \(passage.set)", "Set \(passage.set)",
                        de: "Set \(passage.set)",
                        ru: "Набор \(passage.set)",
                        es: "Serie \(passage.set)",
                        fr: "Série \(passage.set)"))
                    Spacer()
                    Text(number(passage))
                }
                .font(Face.ui(14, weight: .semibold)).foregroundStyle(Palette.ink2)
                Text(title(passage))
                    .font(Face.ui(16, weight: .bold)).foregroundStyle(Palette.ink)
                let action = progress.isReadingInProgress(passage)
                    ? L.t("Continue reading", "Okumaya devam et")
                    : L.t("Read message", "Mesajı oku")
                Button(hasPlus ? action : L.t("Open Pashmak Plus", "Pashmak Plus’ı aç")) {
                    open(passage)
                }
                .buttonStyle(PrimaryButtonStyle())
                if !hasPlus {
                    Text(L.t("Plus opens new messages. You can still review what you’ve learned.",
                             "Yeni mesajlar Plus ile açılır. Öğrendiklerini tekrar edebilirsin."))
                        .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                if !history.isEmpty {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) { extraButton(passage); Spacer(minLength: 0); archive }
                            .fixedSize(horizontal: true, vertical: false)
                        VStack(alignment: .leading, spacing: 0) { extraButton(passage); archive }
                    }
                }
            }
            .card()
        } else if !history.isEmpty {
            VStack(spacing: 10) {
                Mascot(size: 72, happy: true)
                Text(L.t("All \(ReadingCatalog.setCount) sets complete.", "\(ReadingCatalog.setCount) set tamam.",
                    de: "Alle \(ReadingCatalog.setCount) Sets geschafft.",
                    ru: "Все наборы пройдены: \(ReadingCatalog.setCount).",
                    es: "Las \(ReadingCatalog.setCount) series, completas.",
                    fr: "Les \(ReadingCatalog.setCount) séries sont terminées."))
                    .font(Face.display(26)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                archive
            }
            .frame(maxWidth: .infinity)
            .card()
        }
    }

    @ViewBuilder private func extraButton(_ primary: ReadingPassage) -> some View {
        if hasPlus, let extra = progress.nextExtraReading, extra.id != primary.id {
            let label = progress.isReadingInProgress(extra)
                ? L.t("Resume extra", "Ek okumaya dön")
                : L.t("Short reading · Set \(extra.set)", "Ek okuma · Set \(extra.set)",
                    de: "Kurzer Lesetext · Set \(extra.set)",
                    ru: "Короткий текст · Набор \(extra.set)",
                    es: "Lectura breve · Serie \(extra.set)",
                    fr: "Lecture courte · Série \(extra.set)")
            Button(label) { open(extra) }
                .buttonStyle(QuietButtonStyle())
                .accessibilityHint(title(extra))
        }
    }

    private var archive: some View {
        Menu {
            if progress.canListen(hasClip: { speaker.hasClip(for: $0) }) {
                Button(L.t("Listen and choose", "Dinle ve seç")) { listening = true }
            }
            if hasPlus && !extras.isEmpty {
                Menu(L.t("Optional readings", "Ek okumalar")) {
                    ForEach(extras) { reading in
                        Button(title(reading) + " · " + number(reading)) { open(reading) }
                    }
                }
            }
            ForEach(Array(Set(history.map(\.set))).sorted(), id: \.self) { set in
                Menu(ReadingCatalog.title(for: set)) {
                    ForEach(history.filter { $0.set == set }) { reading in
                        let label = progress.replyPractice(for: reading) == nil
                            ? number(reading)
                            : number(reading) + L.t(" · Reply", " · Yanıt dene")
                        Button(label) { open(reading) }
                    }
                }
            }
        } label: {
            Label(L.t("My readings", "Okumalarım"), systemImage: "book")
                .font(Face.ui(15, weight: .semibold))
                .foregroundStyle(Palette.turquoise)
                .frame(minHeight: 44)
        }
    }
}

/// Replays skip warm-ups. For new readings the four due tiles are the same
/// review items as in a base lesson. Never create permanent cards for messages.
struct ReadingSessionView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var passage: ReadingPassage
    var onClose: () -> Void

    @State private var steps: [Step] = []
    @State private var finished = false
    @State private var replaying = false
    @State private var reply: ReadingReply? = nil

    private var permitted: Bool {
        model.progress.canRead(passage, hasPlus: store.lessonAccess)
    }

    var body: some View {
        ZStack {
            if finished {
                completion
            } else if permitted && !steps.isEmpty {
                StepRunner(title: L.t("Set \(passage.set)", "Set \(passage.set)",
                    de: "Set \(passage.set)",
                    ru: "Набор \(passage.set)",
                    es: "Serie \(passage.set)",
                    fr: "Série \(passage.set)"),
                           steps: steps, unit: Curriculum.units.last?.id ?? 1,
                           known: Set(model.progress.learnedLetters),
                           rereading: replaying, reply: reply, onFinish: finish, onClose: onClose)
            } else {
                Palette.background.ignoresSafeArea()
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            guard permitted else { onClose(); return }
            guard steps.isEmpty, !finished else { return }
            replaying = model.progress.finishedReadings.contains(passage.id)
            guard let items = model.progress.beginReading(passage, hasPlus: store.lessonAccess) else {
                onClose()
                return
            }
            reply = replaying ? model.progress.replyPractice(for: passage) : nil
            let warmUp = StepPlanner.warmUp(items)
            steps = warmUp + [.message(passage)]
            Analytics.signal(replaying ? "reading_replay" : "reading_start", ["reading": passage.id])
        }
        .onChange(of: store.hasPlus) { _, _ in
            if !finished && !permitted { onClose() }
        }
    }

    private func finish() {
        guard permitted, !finished else { onClose(); return }
        if replaying {
            model.finishReplay(passage, showing: reply)
            onClose()
            return
        }
        model.finishReading(passage, hasPlus: store.lessonAccess)
        Haptic.good()
        withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { finished = true }
    }

    private var completion: some View {
        VStack(spacing: 18) {
            VStack(spacing: 18) {
                Spacer()
                Mascot(size: 104, happy: true)
                Text(L.t("Reading complete.", "Okuma tamam."))
                    .font(Face.display(32)).foregroundStyle(Palette.ink)
                Text(ReadingCatalog.title(for: passage.set))
                    .font(Face.ui(17, weight: .medium)).foregroundStyle(Palette.ink)
                let count = min(3, model.progress.sessionsThisWeek())
                Text(L.t("This week \(count)/3", "Bu hafta \(count)/3",
                    de: "Diese Woche \(count)/3",
                    ru: "На этой неделе \(count)/3",
                    es: "Esta semana \(count)/3",
                    fr: "Cette semaine \(count)/3"))
                    .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                Spacer()
            }
            .multilineTextAlignment(.center)
            .lessonViewport(alignment: .center)
            Button(L.t("Back to the courtyard", "Avluya dön"), action: onClose)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .multilineTextAlignment(.center)
    }
}
