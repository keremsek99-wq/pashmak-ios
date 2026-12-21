/// Preserve the learner's first example, then make room for the contrast
/// used in this lesson. Never pull a word from a later letter group.
private extension SessionPlan {
    var practiceOrder: [Word] {
        let companion: String
        switch (unit, index) {
        case (1, 1) where words.first?.text == "ما": companion = "من" // we / I
        case (2, 0): companion = "برادر" // non-joining letters
        case (2, 1): companion = "راه"   // a word ending in he
        case (4, 1): companion = "سلام"  // greeting
        case (7, 1): companion = "صبح"  // used in the next greeting
        case (8, 0): companion = "حاضر" // contrast with غذا
        default: return words
        }
        guard let position = words.firstIndex(where: { $0.text == companion }),
              position > 1 else { return words }
        var ordered = words
        let example = ordered.remove(at: position)
        ordered.insert(example, at: 1)
        return ordered
    }
}

public extension LearnerProgress {
    func buildWords(for plan: SessionPlan) -> [Word] {
        let limit = plan.closingLine == nil ? 2 : 3
        return plan.practiceOrder.prefix(limit).filter { Script.letterChars(of: $0.text).count >= 2 }
    }

    /// The final lesson reserves the first slots for words the learner has
    /// not read yet. A change of goal between sessions must not skip a word.
    func lessonWords(for plan: SessionPlan, reviewIDs: Set<String> = [],
                     prioritizing due: Set<String> = []) -> [Word] {
        guard plan.closingLine != nil else { return Array(plan.practiceOrder.prefix(5)) }
        let unread = plan.words.filter { reviews["w:\($0.text)"] == nil }
        let seen = plan.words.filter { reviews["w:\($0.text)"] != nil }
        // No additional slots. Keep the original goal order inside each group.
        let ready = seen.filter { due.contains("w:\($0.text)") }
        let other = seen.filter { !due.contains("w:\($0.text)") }
        var result = Array((unread + ready + other).prefix(7))

        // Lesson 6: vav makes the colloquial form of bread readable.
        // Only replace a repeat. This is a demonstration, not an extra
        // scheduled review. If bread was in the warm-up, it already appeared.
        guard plan.unit == 2, plan.index == 2, result.count > unread.count,
              !reviewIDs.contains("w:نان"), reviews["w:نان"]?.kind == .word,
              let bread = Curriculum.units.first(where: { $0.id == 1 })?.words.first(where: { $0.text == "نان" }),
              !result.contains(where: { $0.id == bread.id }) else { return result }
        let known = Set(learnedLetters)
        guard Script.isReadable(bread.text, with: known),
              bread.spokenShown(knowing: known) != nil else { return result }
        result[result.count - 1] = bread
        return result
    }
}
