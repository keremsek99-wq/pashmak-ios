import SwiftUI
import PashmakKit

/// The learner's progress, saved as JSON in Application Support after every change. Nothing leaves the phone.
@MainActor
final class AppModel: ObservableObject {
    @Published var progress: LearnerProgress {
        didSet { save() }
    }
    /// Set by the pashmak://nowruz link (the In-App Event opens it).
    @Published var showNowruz = false

    var nowruzSeason: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "demoNowruz") { return true }
        #endif
        return Nowruz.isSeason(Date())
    }

    private let url: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("progress.json")
    }()

    init() {
        if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode(LearnerProgress.self, from: data) {
            progress = saved
        } else {
            progress = LearnerProgress()
        }
        // The day-5 reminder of a free week started later quotes this count.
        FreeWeek.letters = progress.learnedLetterCount
    }

    private func save() {
        #if DEBUG
        // Screenshot fixtures are not the learner's real progress.
        guard Demo.screen == nil else { return }
        #endif
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }

    func finishOnboarding(_ reason: Reason) {
        var updated = progress
        updated.reason = reason
        updated.onboardingDone = true
        progress = updated
        Telemetry.record(.onboardingDone)
    }

    func answerListening(_ card: ListeningCard, choice: Word) -> Bool {
        var updated = progress
        guard updated.answerListening(card, choice: choice) else { return false }
        progress = updated
        return true
    }

    func finishReplay(_ reading: ReadingPassage, showing reply: ReadingReply?) {
        var updated = progress
        if updated.finishReplay(reading, showing: reply) { progress = updated }
    }

    func finishReading(_ reading: ReadingPassage, hasPlus: Bool) {
        var updated = progress
        if updated.finishReading(reading, hasPlus: hasPlus) {
            progress = updated
            Telemetry.record(.readingCompleted)
        }
        Task { await Reminders.reschedule(progress) }
    }

    var nextSession: SessionPlan? { progress.nextSession() }

    var dueReviews: [ReviewItem] { progress.dueReviews() }

    /// Every tile that is due now; a re-glaze takes up to six at a time.
    var dueCount: Int { progress.dueReviews(limit: .max).count }

    /// Save each due tile immediately, even if the learner exits halfway.
    func answerReview(_ id: String, success: Bool) {
        progress.record(reviewOf: id, success: success)
    }

    func beginLesson(_ session: SessionPlan, hasPlus: Bool) -> LessonRun? {
        var copy = progress
        guard let run = copy.beginLesson(session, hasPlus: hasPlus) else { return nil }
        if progress != copy { progress = copy }
        return run
    }

    func answerLesson(_ run: LessonRun, at position: Int, success: Bool, hasPlus: Bool) -> Bool {
        var copy = progress
        guard copy.answerLesson(run, at: position, success: success, hasPlus: hasPlus) else { return false }
        progress = copy
        if copy.isDone(run.plan) {
            Telemetry.record(.lessonCompleted(FunnelLesson.number(for: run.plan)))
            let finished = Date()
            Task {
                let reglaze = await Reminders.reschedule(progress)
                await TrialReminder.update(letters: progress.learnedLetterCount)
                await TrialNudge.reschedule(lastActivity: finished, avoiding: reglaze,
                                            hasNextSession: progress.nextSession() != nil)
            }
        }
        return true
    }

    func finishReglaze(count: Int) {
        progress.sessionDates.append(Date())
        Telemetry.record(.reglazeDone)
        Task { await Reminders.reschedule(progress) }
    }

    /// `source` is where the switch was flipped, for the funnel count of the system prompt's answer (FunnelNotif).
    func setReminders(_ on: Bool, source: String = FunnelNotif.settings) async {
        if on {
            let granted = await NotificationPermission.request(source: source)
            progress.remindersOn = granted
        } else {
            progress.remindersOn = false
        }
        await Reminders.reschedule(progress)
    }

    /// The tile state for a letter on the courtyard board.
    func state(of char: Character) -> TileState {
        guard progress.learnedLetters.contains(char) else { return .locked }
        let fade = progress.fade(ofLetter: char)
        return fade > 0 ? .faded(fade) : .learned
    }

    /// Letters the learner meets next.
    var nextLetters: [Character] {
        nextSession?.newLetters ?? []
    }

    #if DEBUG
    func resetForTesting() { progress = LearnerProgress() }
    #endif
}
