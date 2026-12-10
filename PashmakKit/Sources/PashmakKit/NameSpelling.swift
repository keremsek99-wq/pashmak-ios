import Foundation

/// Spells a name written in Latin letters with Persian letters, by sound. Names often have more than one accepted spelling,
/// so the result is a first suggestion the learner can change.
public enum NameSpelling {
    private static let digraphs: [(String, String)] = [
        ("kh", "خ"), ("sh", "ش"), ("ch", "چ"), ("zh", "ژ"), ("gh", "ق"), ("ph", "ف"),
        ("th", "ت"), ("ck", "ک"), ("oo", "و"), ("ou", "و"), ("ee", "ی"), ("ei", "ی"), ("ai", "ای"), ("ay", "ای")
    ]

    private static let consonants: [Character: String] = [
        "b": "ب", "c": "ک", "d": "د", "f": "ف", "g": "گ", "h": "ه", "j": "ج", "k": "ک", "l": "ل",
        "m": "م", "n": "ن", "p": "پ", "q": "ک", "r": "ر", "s": "س", "t": "ت", "v": "و", "w": "و",
        "x": "کس", "y": "ی", "z": "ز"
    ]

    public static func persian(for latin: String) -> String {
        latin
            .split(whereSeparator: { $0 == " " || $0 == "-" })
            .map { spellWord(String($0)) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    static func spellWord(_ raw: String) -> String {
        var prepared = raw.lowercased()
        for (from, to) in [("ş", "sh"), ("ç", "ch"), ("ğ", ""), ("ı", "i"), ("ß", "ss")] {
            prepared = prepared.replacingOccurrences(of: from, with: to)
        }
        let folded = prepared.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
            .lowercased()
            .filter { $0.isLetter }
        let chars = Array(folded)
        guard !chars.isEmpty else { return "" }
        var out = ""
        var i = 0
        var previous: Character?
        while i < chars.count {
            let isFirst = i == 0
            let isLast = i == chars.count - 1
            if i + 1 < chars.count, let pair = digraphs.first(where: { $0.0 == String(chars[i...(i + 1)]) }) {
                out += isFirst && ["oo", "ou", "ee", "ei", "ai", "ay"].contains(pair.0) ? "ا" + pair.1 : pair.1
                previous = chars[i + 1]
                i += 2
                continue
            }
            let ch = chars[i]
            if ch == previous && !"aeiou".contains(ch) {
                i += 1
                continue
            }
            switch ch {
            case "a":
                out += isFirst ? "آ" : "ا"
            case "e":
                if isFirst { out += "ا" } else if isLast { out += "ه" }
            case "i":
                out += isFirst ? "ای" : "ی"
            case "o":
                out += isFirst ? "او" : "و"
            case "u":
                out += isFirst ? "او" : "و"
            case "y" where !isFirst:
                out += "ی"
            default:
                out += consonants[ch] ?? ""
            }
            previous = ch
            i += 1
        }
        return out
    }
}
