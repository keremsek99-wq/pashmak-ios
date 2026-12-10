import Foundation

/// Nowruz, the Persian New Year at the spring equinox. A free seasonal page: the letter س, the seven
/// things of the Haft-sin table that all start with it, and the greetings. Backs the App Store In-App Event.
public enum Nowruz {
    public static let letter: Character = "س"

    public static let greeting = Line("نوروز مبارک", "Happy Nowruz", tr: "Nevruzun kutlu olsun")
    public static let newYear = Line("سال نو مبارک", "Happy New Year", tr: "Yeni yılın kutlu olsun")

    /// The seven S's of the Haft-sin table and what each stands for.
    public static let haftSin: [Word] = [
        Word("سبزه", "sprouts · rebirth", tr: "filiz · yeniden doğuş", turkish: "sebze"),
        Word("سمنو", "samanu, sweet wheat pudding · plenty", tr: "semenu, buğday tatlısı · bolluk"),
        Word("سنجد", "oleaster fruit · love", tr: "iğde · sevgi"),
        Word("سیر", "garlic · health", tr: "sarımsak · sağlık"),
        Word("سیب", "apple · beauty", tr: "elma · güzellik"),
        Word("سماق", "sumac · sunrise", tr: "sumak · gün doğumu", turkish: "sumak"),
        Word("سرکه", "vinegar · patience", tr: "sirke · sabır", turkish: "sirke")
    ]

    public static let pronunciation: [String: String] = [
        "نوروز مبارک": "nowruz mobārak", "سال نو مبارک": "sāl-e no mobārak",
        "سبزه": "sabze", "سمنو": "samanu", "سنجد": "senjed", "سیر": "sir", "سیب": "sib",
        "سماق": "somāgh", "سرکه": "serke"
    ]

    /// The page shows from 7 March to 3 April, around the equinox and Sizdah Bedar, every year.
    public static func isSeason(_ date: Date, calendar: Calendar = .current) -> Bool {
        let parts = calendar.dateComponents([.month, .day], from: date)
        guard let month = parts.month, let day = parts.day else { return false }
        return (month == 3 && day >= 7) || (month == 4 && day <= 3)
    }
}
