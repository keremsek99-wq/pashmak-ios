import Foundation

/// One step of a session or a re-glaze.
public enum Step: Hashable, Sendable {
    case meet(Character)
    case pick(Character, reviewID: String?)
    case build(Word)
    case read(Word, reviewID: String?)
    case line(Line)
    case message(ReadingPassage)

    public var id: String {
        switch self {
        case .meet(let c): return "meet-\(c)"
        case .pick(let c, let r): return "pick-\(c)-\(r ?? "")"
        case .build(let w): return "build-\(w.text)"
        case .read(let w, let r): return "read-\(w.text)-\(r ?? "")"
        case .line(let l): return "line-\(l.text)"
        case .message(let passage): return "message-\(passage.id)"
        }
    }
}

public enum StepPlanner {
    private static let allWords: [String: Word] = {
        var map: [String: Word] = [:]
        for word in Curriculum.units.flatMap(\.words) where map[word.text] == nil { map[word.text] = word }
        return map
    }()

    /// Build from the original plan, including the IDs of warm-ups already answered.
    static func lesson(_ plan: SessionPlan, progress: LearnerProgress, warmUpIDs: [String],
                       closingDue: [String: Date]) -> [Step] {
        var steps: [Step] = []
        for letter in plan.newLetters {
            steps.append(.meet(letter))
            steps.append(.pick(letter, reviewID: nil))
        }
        for word in progress.buildWords(for: plan) { steps.append(.build(word)) }
        for word in progress.lessonWords(for: plan, reviewIDs: Set(warmUpIDs), prioritizing: Set(closingDue.keys)) {
            steps.append(.read(word, reviewID: nil))
        }
        let known = Set(progress.learnedLetters + plan.newLetters)
        if let line = CoursePrompts.finalLine(for: plan, known: known) { steps.append(.line(line)) }
        return steps
    }

    fileprivate static func selectedClosingCards(in main: [Step], from candidates: [String: Date]) -> [String: Date] {
        let reads = Set(main.compactMap { step -> String? in
            if case .read(let word, nil) = step { return "w:" + word.text }
            return nil
        })
        return candidates.filter { reads.contains($0.key) }
    }

    public static func warmUp(_ items: [ReviewItem]) -> [Step] {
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

/// Only stable keys, the starting goal and explicit answers are written to disk.
/// Opening a lesson never awards a letter, sets a date or creates a review.
public struct LessonDraft: Codable, Equatable, Sendable {
    public let id: String
    let reason: Reason?
    let warmUpIDs: [String]
    var pendingWarmUpIDs: [String]
    let stepIDs: [String]
    var completed = 0
    var answers: [String: Bool] = [:]
    // Optional so a saved v4 lesson resumes at the original confirmed step.
    var retryLetterIDs: Set<String>? = nil
    var reviewedAfterAnswer: Set<String> = []
    // Frozen due dates prevent fresh cards from moving into an interrupted lesson.
    // A v5 draft has no snapshot and keeps its original order and grading.
    var closingDue: [String: Date]? = nil

    public var hasProgress: Bool {
        completed > 0 || pendingWarmUpIDs.count < warmUpIDs.count
    }

    fileprivate func matches(_ steps: [Step]) -> Bool {
        guard steps.indices.contains(completed), steps.map(\.id) == stepIDs,
              completed == 0 || pendingWarmUpIDs.isEmpty,
              warmUpIDs.count <= 4, Set(warmUpIDs).count == warmUpIDs.count,
              warmUpIDs.filter({ pendingWarmUpIDs.contains($0) }) == pendingWarmUpIDs else { return false }
        let answered = steps.prefix(completed).compactMap { step -> String? in
            if case .read(let word, nil) = step { return word.text }
            return nil
        }
        return Set(answers.keys) == Set(answered) && reviewedAfterAnswer.isSubset(of: answers.keys)
    }
}

/// Keep the full step count on the bar and the original reading positions after a restart.
public struct LessonRun: Sendable {
    public let plan: SessionPlan
    public let steps: [Step]
    public let startIndex: Int
    fileprivate let warmUpCount: Int
    fileprivate let stepIDs: [String]
    fileprivate let closingDue: [String: Date]

    public func isClosingReview(_ word: Word) -> Bool {
        closingDue["w:\(word.text)"] != nil
    }
}

extension LearnerProgress {
    /// A newly read word, an earlier build or a warm-up is not an independent recall.
    /// Use only this unit’s existing cards. Lesson six’s outside example stays ungraded.
    private func closingCandidates(_ plan: SessionPlan, warmUp: [String], now: Date?) -> [String: Date] {
        guard plan.closingLine != nil else { return [:] }
        let excluded = Set(warmUp).union(buildWords(for: plan).map { "w:" + $0.text })
        var dates: [String: Date] = [:]
        for word in plan.words {
            let id = "w:" + word.text
            guard !excluded.contains(id), let item = reviews[id], item.kind == .word,
                  item.id == id else { continue }
            if let now, !ReviewSchedule.isDue(item, now: now) { continue }
            dates[id] = item.due
        }
        return dates
    }

    /// A changed goal takes effect in the next lesson. Re-evaluate access on every open.
    public mutating func beginLesson(_ requested: SessionPlan, hasPlus: Bool, now: Date = Date()) -> LessonRun? {
        guard let current = nextSession(), requested.id == current.id,
              Access.isOpen(current, hasPlus: hasPlus) else { return nil }
        if var draft = lessonDraft, draft.id == current.id, draft.warmUpIDs.count <= 4,
           let plan = Curriculum.sessions(for: current.unit, reason: draft.reason).first(where: { $0.id == current.id }) {
            // Recheck membership, not today's due date. An outside review can change
            // the schedule, but cannot rewrite the saved order of an open lesson.
            let valid = closingCandidates(plan, warmUp: draft.warmUpIDs, now: nil)
            let frozen = (draft.closingDue ?? [:]).filter { valid[$0.key] != nil }
            let main = StepPlanner.lesson(plan, progress: self, warmUpIDs: draft.warmUpIDs, closingDue: frozen)
            let items = draft.warmUpIDs.compactMap { reviews[$0] }
            if draft.matches(main), items.map(\.id) == draft.warmUpIDs, StepPlanner.warmUp(items).count == items.count {
                let selected = StepPlanner.selectedClosingCards(in: main, from: frozen)
                draft.closingDue = selected.isEmpty ? nil : selected
                // A stale flag cannot turn a future pick into a confirmed miss.
                if let retryIDs = draft.retryLetterIDs {
                    let confirmed = main.prefix(draft.completed).compactMap { step -> String? in
                        guard case .pick(let letter, nil) = step else { return nil }
                        return "l:\(letter)"
                    }
                    let valid = retryIDs.intersection(confirmed)
                    draft.retryLetterIDs = valid.isEmpty ? nil : valid
                }
                // A separate review round may have answered a later card out of order.
                let pending = items.filter { draft.pendingWarmUpIDs.contains($0.id) && ReviewSchedule.isDue($0, now: now) }
                draft.pendingWarmUpIDs = pending.map(\.id)
                let answered = items.filter { !draft.pendingWarmUpIDs.contains($0.id) }
                lessonDraft = draft
                return LessonRun(plan: plan, steps: StepPlanner.warmUp(answered + pending) + main,
                                 startIndex: answered.count + draft.completed,
                                 warmUpCount: items.count, stepIDs: draft.stepIDs, closingDue: selected)
            }
        }

        // Invalid or obsolete data can restart this one lesson, never the entire course.
        let due = dueReviews(now: now, limit: 4).filter { !StepPlanner.warmUp([$0]).isEmpty }
        let ids = due.map(\.id)
        let candidates = closingCandidates(current, warmUp: ids, now: now)
        let main = StepPlanner.lesson(current, progress: self, warmUpIDs: ids, closingDue: candidates)
        guard !main.isEmpty else { return nil }
        let keys = main.map(\.id)
        let selected = StepPlanner.selectedClosingCards(in: main, from: candidates)
        lessonDraft = LessonDraft(id: current.id, reason: reason, warmUpIDs: ids,
                                  pendingWarmUpIDs: ids, stepIDs: keys,
                                  closingDue: selected.isEmpty ? nil : selected)
        return LessonRun(plan: current, steps: StepPlanner.warmUp(due) + main, startIndex: 0,
                         warmUpCount: due.count, stepIDs: keys, closingDue: selected)
    }

    /// Commit each answer exactly once. The final answer and the completion share one save.
    @discardableResult
    public mutating func answerLesson(_ run: LessonRun, at position: Int, success: Bool,
                                      hasPlus: Bool, now: Date = Date()) -> Bool {
        guard var draft = lessonDraft, draft.id == run.plan.id, draft.stepIDs == run.stepIDs,
              (draft.closingDue ?? [:]) == run.closingDue,
              Access.isOpen(run.plan, hasPlus: hasPlus), !isDone(run.plan),
              run.steps.indices.contains(position), position >= run.startIndex,
              run.warmUpCount == draft.warmUpIDs.count,
              position == run.warmUpCount - draft.pendingWarmUpIDs.count + draft.completed else { return false }
        let step = run.steps[position]
        if position < run.warmUpCount {
            switch step {
            case .pick(_, .some(let id)), .read(_, .some(let id)):
                guard draft.pendingWarmUpIDs.first == id, reviews[id] != nil else { return false }
                // A clock change can move this tile back into the future.
                if let item = reviews[id], ReviewSchedule.isDue(item, now: now) {
                    record(reviewOf: id, success: success, now: now)
                } else {
                    lessonDraft?.pendingWarmUpIDs.removeFirst()
                }
                return true
            default: return false
            }
        }
        guard draft.pendingWarmUpIDs.isEmpty, draft.stepIDs.indices.contains(draft.completed),
              draft.stepIDs[draft.completed] == step.id else { return false }
        if case .pick(let letter, nil) = step, !success {
            var retries = draft.retryLetterIDs ?? []
            retries.insert("l:\(letter)")
            draft.retryLetterIDs = retries
        }
        if case .read(let word, nil) = step {
            draft.answers[word.text] = success
            let id = "w:" + word.text
            // Save a real recall now. If a separate review changed its due date,
            // the saved question can still be read, but is never scored twice.
            if let due = run.closingDue[id], let item = reviews[id], item.due == due,
               ReviewSchedule.isDue(item, now: now) {
                record(reviewOf: id, success: success, now: now)
            }
        }
        if position == run.steps.count - 1 {
            // A newer courtyard review takes priority over an earlier in-lesson miss.
            let effective = draft.answers.filter {
                let id = "w:" + $0.key
                // A word can appear again after the warm-up. The later exercise
                // must not undo the actual review by moving its due date to now.
                return !draft.reviewedAfterAnswer.contains($0.key) && run.closingDue[id] == nil
                    && (run.plan.closingLine == nil || !draft.warmUpIDs.contains(id))
            }
            complete(run.plan, readings: effective, now: now)
        } else {
            draft.completed += 1
            lessonDraft = draft
        }
        return true
    }
}
