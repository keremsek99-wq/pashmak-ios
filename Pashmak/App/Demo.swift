#if DEBUG
import SwiftUI
import PashmakKit

/// Debug-only screenshot mode: `-demoScreen <name> [-demoSessions N] [-demoName Sara]` opens one screen
/// in a fixed state, so scripts/screenshots.sh can capture every screen on a simulator.
enum Demo {
    static var screen: String? { UserDefaults.standard.string(forKey: "demoScreen") }

    static func progress() -> LearnerProgress {
        let defaults = UserDefaults.standard
        var progress = LearnerProgress()
        progress.onboardingDone = true
        progress.reason = .family
        progress.name = defaults.string(forKey: "demoName") ?? "Sara"
        progress.nameInPersian = NameSpelling.persian(for: progress.name)
        let sessions = defaults.integer(forKey: "demoSessions")
        // Done a few days ago, so the first tiles are due and show as faded.
        let start = Date().addingTimeInterval(-6 * 86_400)
        var done = 0
        while done < sessions, let next = progress.nextSession() {
            progress.complete(next, now: start.addingTimeInterval(Double(done) * 3_600))
            done += 1
        }
        return progress
    }
}

struct DemoRoot: View {
    var screen: String
    @EnvironmentObject private var model: AppModel

    private var unit: CourseUnit { Curriculum.units[4] }
    private var khane: Word { Curriculum.units[4].words[0] }

    var body: some View {
        content
            .background(Palette.background.ignoresSafeArea())
            .onAppear { model.progress = Demo.progress() }
    }

    @ViewBuilder private var content: some View {
        switch screen {
        case "start": FirstWordView {}
        case "firstword": FirstWordView(startJoined: true) {}
        case "why": ReasonView { _ in }
        case "paywall": PaywallView(context: .onboarding) {}
        case "meet": MeetLetterStep(char: "پ", known: Curriculum.knownLetters(throughUnit: 4).union(["خ", "گ"])) {}
        case "pick": PickLetterStep(target: "پ", known: Curriculum.knownLetters(throughUnit: 5)) { _ in }
        case "build": BuildWordStep(word: Curriculum.units[1].words[0], known: Curriculum.knownLetters(throughUnit: 2)) {}
        case "read": ReadWordStep(word: Curriculum.units[1].words[1], unit: 2, known: Curriculum.knownLetters(throughUnit: 2),
                                  isReview: false, position: (2, 5)) { _ in }
        case "card": ReadWordStep(word: khane, unit: 5, known: Curriculum.knownLetters(throughUnit: 5),
                                  isReview: false, position: (3, 8), startRevealed: true) { _ in }
        case "line": LineStep(line: Curriculum.units[5].line, known: Curriculum.knownLetters(throughUnit: 6), startRevealed: true) {}
        case "finish": FinishView(plan: Curriculum.sessions(for: 2)[2]) {}
        case "namecard": NameCardView()
        case "settings": SettingsView()
        case "session": SessionView(plan: Curriculum.sessions(for: 1)[1]) {}
        default: HomeView()
        }
    }
}
#endif
