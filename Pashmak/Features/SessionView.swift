import SwiftUI
import StoreKit
import PashmakKit

/// Due cards are saved individually. Lesson readings are committed with the lesson.
struct StepRunner: View {
    var title: String
    var steps: [Step]
    var unit: Int
    var known: Set<Character>
    var lesson: LessonRun? = nil
    var rereading = false
    var reply: ReadingReply? = nil
    var onFinish: () -> Void
    var onClose: () -> Void

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var advanced = 0
    @State private var leaving = false
    @State private var highlighting = false
    private var index: Int { (lesson?.startIndex ?? 0) + advanced }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                CloseButton {
                    leaving = true
                    if model.progress.remindersOn { Task { await Reminders.reschedule(model.progress) } }
                    onClose()
                }
                StepBar(done: index, total: steps.count)
                    .frame(minWidth: CGFloat(steps.count) * 5)
                Text(title)
                    .font(Face.ui(13, weight: .semibold))
                    .foregroundStyle(Palette.ink2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            if index < steps.count {
                stepView(steps[index], at: index)
                    .id(steps[index].id + "-\(index)")
                    .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .leading).combined(with: .opacity), removal: .opacity))
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear { noteStep() }
        .onChange(of: index) { _, _ in noteStep() }
    }

    /// The step a learner reached in a free session, for the funnel counts. Re-glazes and readings send nothing.
    private func noteStep() {
        guard let lesson, FunnelLesson.tracksSteps(lesson.plan),
              let key = FunnelStep.key(for: steps, at: index) else { return }
        Telemetry.record(.lessonStep(FunnelLesson.number(for: lesson.plan), key))
    }

    @ViewBuilder private func stepView(_ step: Step, at position: Int) -> some View {
        switch step {
        case .meet(let char):
            MeetLetterStep(char: char, known: known, onNext: { next(from: position) })
        case .pick(let char, let reviewID):
            let available = reviewID == nil ? known : Set(model.progress.learnedLetters)
            PickLetterStep(target: char, known: available, onDone: { firstTry in next(from: position, success: firstTry) })
        case .build(let word):
            BuildWordStep(word: word, known: known, onDone: { next(from: position) })
        case .read(let word, let reviewID):
            let available = reviewID == nil ? known : Set(model.progress.learnedLetters)
            let closing = lesson?.isClosingReview(word) == true && reviewID == nil
            ReadWordStep(word: word, unit: unit, known: available, isReview: reviewID != nil,
                         position: readPosition, closingReview: closing,
                         example: reviewID != nil || closing ? model.progress.practiceExample(for: word) : nil,
                         onDone: { gotIt in next(from: position, success: gotIt) })
        case .line(let line):
            let preview = line == CoursePrompts.preview
            LineStep(line: line, known: known,
                     heading: preview ? L.t("A short message", "Kısa bir mesaj") : nil,
                     prompt: preview ? L.t("What do they want to know?", "Neyi öğrenmek istiyorlar?") : ReadingCues.line(unit),
                     latin: preview ? CoursePrompts.previewLatin : nil,
                     onDone: { next(from: position) })
        case .message(let reading):
            let line = Line(reading.text, reading.meaning, tr: reading.meaningTR, spoken: reading.spoken)
            let focus = ReadingFocus.forPassage(reading)
            let question = rereading ? focus.map { L.t($0.replayPrompt, $0.replayPromptTR) } : nil
            let exercise = rereading ? reply : nil
            let task = exercise.map { L.t($0.prompt, $0.promptTR) }
            let heading = exercise == nil ? L.t("Read the message", "Mesajı oku") : L.t("Your turn", "Sıra sende")
            LineStep(line: line, known: known,
                     heading: heading, prompt: task ?? question ?? L.t(reading.prompt, reading.promptTR),
                     latin: reading.latin, spokenLatin: reading.spokenLatin, focus: focus, reply: exercise,
                     onDone: { next(from: position) })
        }
    }

    private var readPosition: (Int, Int) {
        let reads = steps.enumerated().filter { if case .read(_, nil) = $0.element { return true } else { return false } }
        let position = (reads.firstIndex { $0.offset == index } ?? 0) + 1
        return (position, reads.count)
    }

    private func next(from position: Int, success: Bool = true) {
        guard !leaving, !highlighting, position == index, steps.indices.contains(position) else { return }
        if let lesson {
            guard model.answerLesson(lesson, at: position, success: success, hasPlus: store.lessonAccess) else {
                leaving = true
                onClose()
                return
            }
        } else {
            switch steps[position] {
            case .pick(_, .some(let id)), .read(_, .some(let id)):
                model.answerReview(id, success: success)
            default: break
            }
        }
        if case .pick = steps[position] {
            // Persist before the highlight so even an immediate exit retains this step.
            highlighting = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { advance(from: position) }
        } else {
            advance(from: position)
        }
    }

    private func advance(from position: Int) {
        guard !leaving, position == index else { return }
        if index + 1 >= steps.count {
            leaving = true
            onFinish()
        } else {
            highlighting = false
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { advanced += 1 }
        }
    }
}

/// A full session: the steps, then the finish card.
struct SessionView: View {
    var plan: SessionPlan
    var onClose: () -> Void

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lesson: LessonRun?
    @State private var finished = false

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()
            if finished {
                FinishView(plan: plan, onClose: onClose)
            } else if let lesson {
                StepRunner(title: L.t("Unit \(plan.unit) · \(plan.index + 1)/3", "Ünite \(plan.unit) · \(plan.index + 1)/3",
                    de: "Lektion \(plan.unit) · \(plan.index + 1)/3",
                    ru: "Раздел \(plan.unit) · \(plan.index + 1)/3",
                    es: "Unidad \(plan.unit) · \(plan.index + 1)/3",
                    fr: "Unité \(plan.unit) · \(plan.index + 1)/3"),
                           steps: lesson.steps, unit: plan.unit,
                           known: Curriculum.knownLetters(throughUnit: plan.unit - 1).union(sessionLetters),
                           lesson: lesson,
                           onFinish: {
                               if FunnelLesson.tracksSteps(plan) {
                                   Telemetry.record(.lessonStep(FunnelLesson.number(for: plan), FunnelStep.win))
                               }
                               withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { finished = true }
                           },
                           onClose: onClose)
            }
        }
        .onAppear {
            guard lesson == nil, !finished else { return }
            guard let started = model.beginLesson(plan, hasPlus: store.lessonAccess) else { onClose(); return }
            lesson = started
        }
        .onChange(of: store.lessonAccess) { _, allowed in
            if !finished && !Access.isOpen(plan, hasPlus: allowed) { onClose() }
        }
    }

    /// Letters of this unit met up to and including this session.
    private var sessionLetters: Set<Character> {
        Set(Curriculum.sessions(for: plan.unit).filter { $0.index <= plan.index }.flatMap(\.newLetters))
    }
}

/// Re-glazing: only the due tiles, about two minutes.
struct ReglazeView: View {
    var onClose: () -> Void
    @EnvironmentObject private var model: AppModel
    @State private var steps: [Step] = []
    @State private var done = false

    var body: some View {
        Group {
            if done {
                VStack(spacing: 18) {
                    Spacer()
                    Mascot(size: 96, happy: true)
                    Text(model.dueCount > 0 ? L.t("Round complete.", "Bu tur tamam.") : L.t("Bright again.", "Yine parlak."))
                        .font(Face.display(32)).foregroundStyle(Palette.ink)
                    Text(model.dueCount > 0
                         ? L.t("More tiles are ready in your courtyard.", "Avluda tekrar edebileceğin başka karolar var.")
                         : L.t("The tiles you got right come back later. The others come back sooner.",
                               "Doğru bildiğin karolar daha sonra, diğerleri daha erken geri gelir."))
                        .font(Face.ui(16, weight: .regular)).foregroundStyle(Palette.ink2)
                        .multilineTextAlignment(.center)
                    Spacer()
                    Button(L.t("Back to the courtyard", "Avluya dön"), action: onClose)
                        .buttonStyle(PrimaryButtonStyle())
                }
                .padding(24)
            } else if steps.isEmpty {
                VStack(spacing: 16) {
                    Spacer()
                    Text(L.t("Nothing is fading right now.", "Şu an solan karo yok."))
                        .font(Face.ui(18, weight: .semibold)).foregroundStyle(Palette.ink)
                    Spacer()
                    Button(L.t("Close", "Kapat"), action: onClose).buttonStyle(SecondaryButtonStyle())
                }
                .padding(24)
            } else {
                StepRunner(title: L.t("Re-glaze", "Tekrar"), steps: steps, unit: model.progress.finishedUnits.max() ?? 1,
                           known: Set(model.progress.learnedLetters),
                           onFinish: {
                               model.finishReglaze(count: steps.count)
                               withAnimation(Motion.reglaze) { done = true }
                           },
                           onClose: onClose)
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            if steps.isEmpty && !done { steps = StepPlanner.warmUp(model.progress.dueReviews(limit: 6)) }
        }
    }
}

struct FinishView: View {
    var plan: SessionPlan
    var onClose: () -> Void
    @EnvironmentObject private var model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.requestReview) private var requestReview
    @State private var shown = false
    @State private var offerReminder = false

    private var unit: CourseUnit? { Curriculum.units.first { $0.id == plan.unit } }
    private var unitDone: Bool { plan.closingLine != nil }

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 18) {
                Spacer()
                Mascot(size: 104, happy: true)
                    .scaleEffect(shown ? 1 : 0.8)
                    .opacity(shown ? 1 : 0)
                Text(unitDone ? L.t("Unit \(plan.unit) is set.", "Ünite \(plan.unit) tamam.",
                    de: "Lektion \(plan.unit) sitzt.",
                    ru: "Раздел \(plan.unit) пройден.",
                    es: "Unidad \(plan.unit) completada.",
                    fr: "Unité \(plan.unit) acquise.") : L.t("Session done.", "Oturum bitti."))
                    .font(Face.display(34)).foregroundStyle(Palette.ink)
                if unitDone && model.nextSession == nil {
                    Text(L.t("All 32 letters are set. Your first message is waiting in the courtyard.",
                             "32 harf tamam. İlk mesajın Avlu’da seni bekliyor."))
                        .font(Face.ui(17, weight: .medium)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                } else if unitDone, let unit {
                    Text(L.t("You now know the letters in \(unit.readableWords.formatted()) of the 20,000 most common Persian words.", "En sık kullanılan 20.000 Farsça kelimenin \(unit.readableWords.formatted()) tanesindeki tüm harfleri tanıyorsun.",
                        de: "Du kennst jetzt die Buchstaben von \(unit.readableWords.formatted()) der 20.000 häufigsten persischen Wörter.",
                        ru: "Теперь вы знаете все буквы в \(unit.readableWords.formatted()) из 20 000 самых частых персидских слов.",
                        es: "Ya conoces las letras de \(unit.readableWords.formatted()) de las 20.000 palabras persas más comunes.",
                        fr: "Tu connais maintenant les lettres de \(unit.readableWords.formatted()) des 20 000 mots persans les plus courants."))
                        .font(Face.ui(17, weight: .medium)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                } else if !plan.newLetters.isEmpty {
                    HStack(spacing: 12) {
                        ForEach(plan.newLetters.reversed(), id: \.self) { char in
                            TileView(glyph: String(char), size: 64, state: .learned)
                        }
                    }
                    Text(L.t("New tiles set in your courtyard.", "Yeni karolar avluna yerleşti."))
                        .font(Face.ui(16, weight: .regular)).foregroundStyle(Palette.ink2)
                }
                Text(L.t("This week: \(min(model.progress.sessionsThisWeek(), 3)) of 3 sessions. Missed a day? Nothing breaks.", "Bu hafta: 3 oturumdan \(min(model.progress.sessionsThisWeek(), 3)). Bir gün kaçtı mı? Hiçbir şey bozulmaz.",
                    de: "Diese Woche: \(min(model.progress.sessionsThisWeek(), 3)) von 3 Einheiten. Einen Tag verpasst? Nichts geht kaputt.",
                    ru: "На этой неделе: \(min(model.progress.sessionsThisWeek(), 3)) из 3 занятий. Пропустили день? Ничего страшного.",
                    es: "Esta semana: \(min(model.progress.sessionsThisWeek(), 3)) de 3 sesiones. ¿Te saltaste un día? No pasa nada.",
                    fr: "Séances cette semaine : \(min(model.progress.sessionsThisWeek(), 3)) sur 3. Un jour manqué ? Rien ne casse."))
                    .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                if offerReminder { reminderOffer.transition(.opacity) }
                Spacer()
            }
            .multilineTextAlignment(.center)
            .lessonViewport(alignment: .center)
            Button(L.t("Back to the courtyard", "Avluya dön"), action: onClose)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .onAppear {
            Haptic.good()
            withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { shown = true }
            askForRating()
        }
        .task { await checkReminderOffer() }
    }

    /// Once per install, before the system has asked: a quiet offer of the re-glaze reminder,
    /// so the permission prompt comes with a reason instead of right after a purchase.
    private var reminderOffer: some View {
        VStack(spacing: 8) {
            Text(L.t("Want a reminder when tiles start to fade?", "Karolar solmaya başlayınca hatırlatayım mı?"))
                .font(Face.ui(16, weight: .semibold)).foregroundStyle(Palette.ink)
            Text(L.t("At most one reminder a day, and only when something is due. No streaks.",
                     "Günde en fazla bir hatırlatma, yalnızca tekrar zamanı gelince. Seri sayacı yok."))
                .font(Face.ui(13, weight: .regular)).foregroundStyle(Palette.ink2)
            HStack(spacing: 24) {
                Button(L.t("Remind me", "Hatırlat")) { answerReminderOffer(true) }
                Button(L.t("Not now", "Şimdi değil")) { answerReminderOffer(false) }
            }
            .buttonStyle(QuietButtonStyle())
            .font(Face.ui(15, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .card(padding: 14)
    }

    private func checkReminderOffer() async {
        #if DEBUG
        guard Demo.screen == nil else { return }
        #endif
        let defaults = UserDefaults.standard
        let undecided = await NotificationPermission.undecided()
        guard ReminderOffer.shouldOffer(alreadyOffered: defaults.bool(forKey: ReminderOffer.defaultsKey),
                                        remindersOn: model.progress.remindersOn,
                                        permissionUndecided: undecided, unitDone: unitDone) else { return }
        defaults.set(true, forKey: ReminderOffer.defaultsKey)
        withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { offerReminder = true }
    }

    private func answerReminderOffer(_ yes: Bool) {
        withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { offerReminder = false }
        if yes { Task { await model.setReminders(true, source: FunnelNotif.lesson) } }
    }

    /// Apple's rating prompt after a finished unit, once per app version, after the celebration has played.
    private func askForRating() {
        #if DEBUG
        guard Demo.screen == nil else { return }
        #endif
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let defaults = UserDefaults.standard
        guard ReviewAsk.shouldAsk(unitDone: unitDone, askedVersion: defaults.string(forKey: ReviewAsk.defaultsKey), version: version) else { return }
        defaults.set(version, forKey: ReviewAsk.defaultsKey)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { requestReview() }
    }
}
