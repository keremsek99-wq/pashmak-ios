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
