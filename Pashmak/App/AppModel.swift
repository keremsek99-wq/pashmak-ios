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
    }

    private func save() {
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }

    var nextSession: SessionPlan? { progress.nextSession() }

    var dueReviews: [ReviewItem] { progress.dueReviews() }

    /// Every tile that is due now; a re-glaze takes up to six at a time.
    var dueCount: Int { progress.dueReviews(limit: .max).count }

    func finish(_ session: SessionPlan, reviews: [String: Bool]) {
        let unitsBefore = progress.finishedUnits
        var updated = progress
        for (id, success) in reviews { updated.record(reviewOf: id, success: success) }
        updated.complete(session)
        progress = updated
        Analytics.signal("session_complete", ["session": session.id])
        if progress.finishedUnits.count > unitsBefore.count {
            Analytics.signal("unit_complete", ["unit": String(session.unit)])
        }
        Task { await Reminders.reschedule(progress) }
    }

    func finishReglaze(_ results: [String: Bool]) {
        var updated = progress
        for (id, success) in results { updated.record(reviewOf: id, success: success) }
        updated.sessionDates.append(Date())
        progress = updated
        Analytics.signal("reglaze_done", ["items": String(results.count)])
        Task { await Reminders.reschedule(progress) }
    }

    func setReminders(_ on: Bool) async {
        if on {
            let granted = await Reminders.requestPermission()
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
