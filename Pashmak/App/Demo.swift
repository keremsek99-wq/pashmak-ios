#if DEBUG
import SwiftUI
import PashmakKit

/// Debug-only screenshot mode: `-demoScreen <name> [-demoSessions N] [-demoName Sara]` opens one screen
/// in a fixed state, so scripts/screenshots.sh can capture every screen on a simulator.
enum Demo {
    static var screen: String? { UserDefaults.standard.string(forKey: "demoScreen") }
    /// -demoPlus YES shows Home as a Plus member would see it.
    static var plus: Bool { UserDefaults.standard.bool(forKey: "demoPlus") }

    static func progress() -> LearnerProgress {
        let defaults = UserDefaults.standard
        var progress = LearnerProgress()
        progress.onboardingDone = true
        progress.reason = .family
        progress.name = defaults.string(forKey: "demoName") ?? "Sara"
        progress.nameInPersian = NameSpelling.persian(for: progress.name)
        let sessions = screen == "session" ? 1 : defaults.integer(forKey: "demoSessions")
        // By default done a few days ago, so the first tiles are due and show as faded; -demoDaysAgo 0 keeps them bright.
        let daysAgo = defaults.object(forKey: "demoDaysAgo") == nil ? 6 : defaults.integer(forKey: "demoDaysAgo")
        let start = Date().addingTimeInterval(-Double(daysAgo) * 86_400)
        var done = 0
        while done < sessions, let next = progress.nextSession() {
            progress.complete(next, now: start.addingTimeInterval(-Double(sessions - done) * 3_600))
            done += 1
        }
        // Examples: -demoSessions 24 -demoReadings 5 -demoPlus YES
        // or -demoCoreOnly YES to leave every optional reading available.
        let count = max(0, defaults.integer(forKey: "demoReadings"))
        let onlyCore = defaults.bool(forKey: "demoCoreOnly")
        let route = ReadingCatalog.all.filter { !onlyCore || $0.session <= 3 }
        for item in route.prefix(count) {
            _ = progress.finishReading(item, hasPlus: true, now: start)
        }
        return progress
    }
}

struct DemoRoot: View {
    var screen: String
    @State private var seeded = false
    @EnvironmentObject private var model: AppModel

    private var unit: CourseUnit { Curriculum.units[4] }
    private var khane: Word { Curriculum.units[4].words[0] }

    var body: some View {
        Group {
            if seeded { content }
            else { Palette.background.ignoresSafeArea() }
        }
        .background(Palette.background.ignoresSafeArea())
        .onAppear {
            guard !seeded else { return }
            model.progress = Demo.progress()
            seeded = true
        }
    }

    @ViewBuilder private var content: some View {
        switch screen {
        case "start": FirstWordView {}
        case "firstword": FirstWordView(startJoined: true) {}
        case "why": ReasonView { _ in }
        case "paywall": PaywallView(context: .onboarding, source: FunnelSource.onboarding) {}
        case "meet": MeetLetterStep(char: "پ", known: Curriculum.knownLetters(throughUnit: 4).union(["خ", "گ"])) {}
        case "pick": PickLetterStep(target: "پ", known: Curriculum.knownLetters(throughUnit: 5)) { _ in }
        case "build": BuildWordStep(word: Curriculum.units[1].words[0], known: Curriculum.knownLetters(throughUnit: 2), startPlaced: 2) {}
        case "read": ReadWordStep(word: Curriculum.units[1].words[1], unit: 2, known: Curriculum.knownLetters(throughUnit: 2),
                                  isReview: false, position: (2, 5)) { _ in }
        case "card": ReadWordStep(word: khane, unit: 5, known: Curriculum.knownLetters(throughUnit: 5),
                                  isReview: false, position: (3, 8), startRevealed: true) { _ in }
        case "line": LineStep(line: Curriculum.units[5].line, known: Curriculum.knownLetters(throughUnit: 6), startRevealed: true) {}
        case "readingAudio", "readingAudioPrompt", "readingAudioReply":
            let passage = ReadingCatalog.passage(UserDefaults.standard.string(forKey: "demoPassage") ?? "p01s1") ?? ReadingCatalog.all[0]
            let reply = screen == "readingAudioReply" ? ReadingReply.forPassage(passage) : nil
            StepRunner(title: L.t("Set \(passage.set)", "Set \(passage.set)",
                de: "Set \(passage.set)",
                ru: "Набор \(passage.set)",
                es: "Serie \(passage.set)",
                fr: "Série \(passage.set)"),
                       steps: [.message(passage)], unit: Curriculum.units.last?.id ?? 1,
                       known: Set(model.progress.learnedLetters),
                       rereading: reply != nil, reply: reply, onFinish: {}, onClose: {})
        case "finish": FinishView(plan: Curriculum.sessions(for: 2)[2]) {}
        case "namecard": NameCardView()
        case "settings": SettingsView()
        case "session":
            SessionView(plan: Curriculum.sessions(for: 1, reason: .family)[1]) {}
        case "nowruz": NowruzView()
        default: HomeView()
        }
    }
}
#endif
