import Foundation

/// Languages of the interface and of the meanings shown beside Persian.
/// Persian itself is what the app teaches, never the interface language.
public enum AppLanguage: String, CaseIterable, Sendable {
    case en, tr, de, ru, es, fr

    /// The first of the person's preferred languages that the app has, else English.
    public static func detect(_ preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        for tag in preferred {
            let code = tag.split(separator: "-").first.map { $0.lowercased() } ?? ""
            if let language = AppLanguage(rawValue: code) { return language }
        }
        return .en
    }

    /// Fixed for the life of the process, like the system language itself.
    public static let current = detect()
}

/// Picks the text for a language. English and Turkish live next to each other in
/// the source; the other languages are looked up by the English text.
public enum Localized {
    public static func pick(_ en: String, _ tr: String, in language: AppLanguage = .current) -> String {
        switch language {
        case .en: return en
        case .tr: return tr
        default: return Translations.text(for: en, in: language) ?? en
        }
    }

    /// True when every English text in `texts` has a translation in `language`.
    public static func missing(_ texts: [String], in language: AppLanguage) -> [String] {
        guard language != .en, language != .tr else { return [] }
        return texts.filter { Translations.text(for: $0, in: language) == nil }
    }

    /// A Russian count with its noun in the right form: 1 буква, 3 буквы, 5 букв, 21 буква, 12 букв.
    /// `one` is the form after 1, `few` after 2–4, `many` after 0 and 5–20.
    public static func russianCount(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
        let tens = abs(n) % 100, last = abs(n) % 10
        let word: String
        if last == 1 && tens != 11 {
            word = one
        } else if (2...4).contains(last) && !(12...14).contains(tens) {
            word = few
        } else {
            word = many
        }
        return "\(n)\u{00A0}\(word)"
    }
}

enum Translations {
    static func text(for english: String, in language: AppLanguage) -> String? {
        tables[language]?[english]
    }

    private static let tables: [AppLanguage: [String: String]] = {
        var result: [AppLanguage: [String: String]] = [:]
        for language in AppLanguage.allCases where language != .en && language != .tr {
            guard let url = Bundle.module.url(forResource: language.rawValue, withExtension: "json", subdirectory: "i18n"),
                  let data = try? Data(contentsOf: url),
                  let table = try? JSONDecoder().decode([String: String].self, from: data) else { continue }
            result[language] = table
        }
        return result
    }()
}
