/// A single, short example of reading in context at the first paid lesson.
/// It never changes the base vocabulary, the eight unit endings or a review date.
public enum CoursePrompts {
    public static let preview = Line("نان داریم؟", "Do we have bread?", tr: "Ekmeğimiz var mı?")
    public static let previewLatin = "nān dārim?"

    public static func finalLine(for plan: SessionPlan, known: Set<Character>) -> Line? {
        if let original = plan.closingLine { return original }
        guard plan.unit == Access.freeUnits + 1, plan.index == 0,
              Script.isReadable(preview.text, with: known) else { return nil }
        return preview
    }
}
