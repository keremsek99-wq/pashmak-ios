import Foundation

/// Match whole written words only. Removing short vowel marks is safe here;
/// the Persian half-space is part of the word and must not split a verb.
enum PracticeContext {
    static func words(in text: String) -> Set<String> {
        let unmarked = String(Script.scalars(of: text).filter { !Script.isMark($0) })
        return Set(unmarked.split(whereSeparator: { $0.isWhitespace || $0.isPunctuation }).map(String.init))
    }

    private static let readingWords = Dictionary(uniqueKeysWithValues: ReadingCatalog.all.map {
        ($0.id, words(in: $0.text))
    })

    private static let indexedExamples = PracticePhrase.all.map { (phrase: $0, terms: words(in: $0.text)) }

    static func examples(_ target: String, learned: [String: ReviewItem], letters: Set<Character>) -> [PracticePhrase] {
        indexedExamples.filter { example in
            example.terms.contains(target) &&
            example.terms.allSatisfy { learned["w:" + $0]?.kind == .word } &&
            Script.isReadable(example.phrase.text, with: letters)
        }.map { $0.phrase }
    }

    static func contains(_ word: String, in text: ReadingPassage) -> Bool {
        readingWords[text.id]?.contains(word) == true
    }
}

extension LearnerProgress {
    /// First finish an existing draft. Otherwise look for the oldest due missed
    /// word in the already unlocked extras. Preserve the ordinary order on ties.
    public func suggestedExtra(now: Date = Date()) -> ReadingPassage? {
        let extras = availableExtras
        guard extras.count > 1 else { return extras.first }
        for draft in readingDrafts {
            if let open = extras.first(where: { $0.id == draft.id }) { return open }
        }
        let missed = practiceTurns.keys.compactMap { reviews[$0] }.filter {
            $0.kind == .word && ReviewSchedule.isDue($0, now: now)
        }.sorted { $0.due == $1.due ? $0.id < $1.id : $0.due < $1.due }
        for item in missed {
            let word = String(item.id.dropFirst(2))
            if let match = extras.first(where: { PracticeContext.contains(word, in: $0) }) { return match }
        }
        return extras.first
    }

    /// Only show an example after revealing a due, previously missed word.
    /// Never expose a new lesson, a locked message or an answer before the attempt.
    public func practiceExample(for word: Word, now: Date = Date()) -> PracticePhrase? {
        let id = "w:" + word.text
        guard let turn = practiceTurns[id], turn >= 0, let item = reviews[id], item.kind == .word,
              ReviewSchedule.isDue(item, now: now) else { return nil }
        var options: [PracticePhrase] = []
        if !finishedReadings.isEmpty, nextSession() == nil {
            for key in finishedReadings.reversed() {
                if let passage = ReadingCatalog.passage(key), PracticeContext.contains(word.text, in: passage) {
                    options.append(PracticePhrase(passage.text, passage.latin, passage.meaning, passage.meaningTR))
                }
            }
        }
        let completed = Set(completedSessions)
        for unit in Curriculum.units.reversed() {
            let sessions = Curriculum.sessions(for: unit.id)
            guard sessions.allSatisfy({ completed.contains($0.id) }) else { continue }
            let line = unit.line
            if PracticeContext.words(in: line.text).contains(word.text), let reading = Pronunciation.of(line.text) {
                options.append(PracticePhrase(line.text, reading, line.meaning, line.meaningTR))
            }
        }
        if let firstPaid = Curriculum.sessions(for: Access.freeUnits + 1).first,
           isDone(firstPaid), PracticeContext.words(in: CoursePrompts.preview.text).contains(word.text) {
            let line = CoursePrompts.preview
            options.append(PracticePhrase(line.text, CoursePrompts.previewLatin, line.meaning, line.meaningTR))
        }
        options.append(contentsOf: PracticeContext.examples(word.text, learned: reviews, letters: Set(learnedLetters)))
        guard !options.isEmpty else { return nil }
        return options[turn % options.count]
    }
}
