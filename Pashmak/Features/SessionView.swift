import SwiftUI
import PashmakKit

/// One step of a session or a re-glaze.
enum Step: Hashable {
    case meet(Character)
    case pick(Character, reviewID: String?)
    case build(Word)
    case read(Word, reviewID: String?)
    case line(Line)

    var id: String {
        switch self {
        case .meet(let c): return "meet-\(c)"
        case .pick(let c, let r): return "pick-\(c)-\(r ?? "")"
        case .build(let w): return "build-\(w.text)"
        case .read(let w, let r): return "read-\(w.text)-\(r ?? "")"
        case .line(let l): return "line-\(l.text)"
        }
    }
}

enum StepPlanner {
    static let allWords: [String: Word] = {
        var map: [String: Word] = [:]
        for word in Curriculum.units.flatMap(\.words) where map[word.text] == nil { map[word.text] = word }
        return map
    }()

    /// Warm-up (due tiles) → meet each new letter → find it among look-alikes → build words → read words → the unit's line.
    static func steps(for plan: SessionPlan, progress: LearnerProgress) -> [Step] {
        var steps = warmUp(progress.dueReviews(limit: 4))
        for letter in plan.newLetters {
            steps.append(.meet(letter))
            steps.append(.pick(letter, reviewID: nil))
        }
        let words = plan.words
        let buildCount = plan.closingLine == nil ? 2 : 3
        for word in words.prefix(buildCount) where Script.letterChars(of: word.text).count >= 2 {
            steps.append(.build(word))
        }
        for word in words.prefix(plan.closingLine == nil ? 5 : 7) {
            steps.append(.read(word, reviewID: nil))
        }
        if let line = plan.closingLine { steps.append(.line(line)) }
        return steps
    }

    static func warmUp(_ items: [ReviewItem]) -> [Step] {
        items.compactMap { item -> Step? in
            switch item.kind {
            case .letter:
                guard let char = item.id.dropFirst(2).first else { return nil }
                return .pick(char, reviewID: item.id)
            case .word:
                guard let word = allWords[String(item.id.dropFirst(2))] else { return nil }
                return .read(word, reviewID: item.id)
            }
        }
    }
}

/// Runs a list of steps and reports first-try results for the review items it touched.
struct StepRunner: View {
    var title: String
    var steps: [Step]
    var unit: Int
    var known: Set<Character>
    var onFinish: (_ reviews: [String: Bool]) -> Void
    var onClose: () -> Void

    @State private var index = 0
    @State private var reviews: [String: Bool] = [:]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                CloseButton(action: onClose)
                StepBar(done: index, total: steps.count)
                Text(title)
                    .font(Face.ui(13, weight: .semibold))
                    .foregroundStyle(Palette.ink2)
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            if index < steps.count {
                stepView(steps[index])
                    .id(steps[index].id + "-\(index)")
                    .transition(.asymmetric(insertion: .move(edge: .leading).combined(with: .opacity), removal: .opacity))
            }
        }
        .background(Palette.background.ignoresSafeArea())
    }

    @ViewBuilder private func stepView(_ step: Step) -> some View {
        switch step {
        case .meet(let char):
            MeetLetterStep(char: char, known: known, onNext: { next(nil, true) })
        case .pick(let char, let reviewID):
            PickLetterStep(target: char, known: known, onDone: { firstTry in next(reviewID, firstTry) })
        case .build(let word):
            BuildWordStep(word: word, known: known, onDone: { next(nil, true) })
        case .read(let word, let reviewID):
            ReadWordStep(word: word, unit: unit, known: known, isReview: reviewID != nil,
                         position: readPosition, onDone: { gotIt in next(reviewID, gotIt) })
        case .line(let line):
            LineStep(line: line, known: known, onDone: { next(nil, true) })
        }
    }

    private var readPosition: (Int, Int) {
        let reads = steps.enumerated().filter { if case .read = $0.element { return true } else { return false } }
        let position = (reads.firstIndex { $0.offset == index } ?? 0) + 1
        return (position, reads.count)
    }

    private func next(_ reviewID: String?, _ success: Bool) {
        if let reviewID { reviews[reviewID] = success }
        if index + 1 >= steps.count {
            onFinish(reviews)
        } else {
            withAnimation(.easeInOut(duration: 0.25)) { index += 1 }
        }
    }
}

/// A full session: the steps, then the finish card.
struct SessionView: View {
    var plan: SessionPlan
    var onClose: () -> Void

    @EnvironmentObject private var model: AppModel
    @State private var steps: [Step] = []
    @State private var finished = false

    var body: some View {
        Group {
            if finished {
                FinishView(plan: plan, onClose: onClose)
            } else if !steps.isEmpty {
                StepRunner(title: L.t("Unit \(plan.unit) · \(plan.index + 1)/3", "Ünite \(plan.unit) · \(plan.index + 1)/3"),
                           steps: steps, unit: plan.unit,
                           known: Curriculum.knownLetters(throughUnit: plan.unit - 1).union(sessionLetters),
                           onFinish: { reviews in
                               model.finish(plan, reviews: reviews)
                               withAnimation(.easeInOut(duration: 0.3)) { finished = true }
                           },
                           onClose: onClose)
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            if steps.isEmpty { steps = StepPlanner.steps(for: plan, progress: model.progress) }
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
                    Text(L.t("Bright again.", "Yine parlak."))
                        .font(Face.display(32)).foregroundStyle(Palette.ink)
                    Text(L.t("The tiles you got right come back later; the others come back sooner.",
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
                           onFinish: { results in
                               model.finishReglaze(results)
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
    @State private var shown = false

    private var unit: CourseUnit? { Curriculum.units.first { $0.id == plan.unit } }
    private var unitDone: Bool { plan.closingLine != nil }

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Mascot(size: 104, happy: true)
                .scaleEffect(shown ? 1 : 0.8)
                .opacity(shown ? 1 : 0)
            Text(unitDone ? L.t("Unit \(plan.unit) is set.", "Ünite \(plan.unit) tamam.") : L.t("Session done.", "Oturum bitti."))
                .font(Face.display(34)).foregroundStyle(Palette.ink)
            if unitDone, let unit {
                Text(L.t("You can now read \(unit.readableWords.formatted()) of the 20,000 most common Persian words.",
                         "Artık en sık kullanılan 20.000 Farsça kelimeden \(unit.readableWords.formatted()) tanesini okuyabilirsin."))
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
            Text(L.t("This week: \(min(model.progress.sessionsThisWeek(), 3)) of 3 sessions. Missed a day? Nothing breaks.",
                     "Bu hafta: 3 oturumdan \(min(model.progress.sessionsThisWeek(), 3)). Bir gün kaçtı mı? Hiçbir şey bozulmaz."))
                .font(Face.ui(14, weight: .regular)).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
            Spacer()
            Button(L.t("Back to the courtyard", "Avluya dön"), action: onClose)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .onAppear {
            Haptic.good()
            withAnimation(Motion.pick(Motion.complete, reduce: reduceMotion)) { shown = true }
        }
    }
}
