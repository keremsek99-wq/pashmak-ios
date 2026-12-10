import Foundation

/// How each word and line sounds, in plain Latin letters. Hidden until the learner taps "Show sound".
/// ā is the long a of "father"; a is the short a of "cat"; kh and gh are throat sounds; ' is a short catch.
/// Content needs a native speaker's review before release (see README).
public enum Pronunciation {
    public static let latin: [String: String] = [
        // Unit 1
        "بابا": "bābā", "با": "bā", "مامان": "māmān", "نان": "nān", "نون": "nun", "نام": "nām",
        "من": "man", "ما": "mā", "بام": "bām",
        "بابا با مامان": "bābā bā māmān",
        // Unit 2
        "مادر": "mādar", "برادر": "barādar", "در": "dar", "مرد": "mard", "بادام": "bādām", "ماه": "māh",
        "نه": "na", "دو": "do", "او": "u", "راه": "rāh", "نامه": "nāme", "هنر": "honar",
        "مادر و بابا در راه‌اند.": "mādar o bābā dar rāh-and.",
        // Unit 3
        "ایران": "irān", "کار": "kār", "یک": "yek", "بیمار": "bimār", "کتاب": "ketāb", "شب": "shab",
        "تو": "to", "شیر": "shir", "شیرین": "shirin", "تاریک": "tārik", "شما": "shomā",
        "تو کتاب داری؟": "to ketāb dāri?",
        // Unit 4
        "آب": "āb", "سیب": "sib", "سال": "sāl", "است": "ast", "ـه": "-e", "آسمان": "āsemān", "آسمون": "āsemun",
        "دوست": "dust", "سلام": "salām", "دل": "del", "زن": "zan", "زبان": "zabān", "بازار": "bāzār",
        "زمستان": "zemestān", "زمستون": "zemestun", "روز": "ruz",
        "سلام، دوستِ من!": "salām, dust-e man!",
        // Unit 5
        "خانه": "khāne", "خونه": "khune", "خوب": "khub", "خواهر": "khāhar", "دختر": "dokhtar", "خاله": "khāle",
        "گل": "gol", "خیلی": "kheyli", "می‌خواهم": "mikhāham", "می‌خوام": "mikhām", "پدر": "pedar", "پسر": "pesar",
        "فارسی": "fārsi", "پنیر": "panir", "برف": "barf", "پدربزرگ": "pedarbozorg",
        "پدر و مادرم در خانه‌اند.": "pedar o mādaram dar khāne-and.",
        // Unit 6
        "چای": "chāy", "جان": "jān", "جون": "jun", "چشم": "cheshm", "چرا": "cherā", "چه": "che",
        "جوان": "javān", "جوون": "javun", "عمو": "amu", "عمه": "amme", "عشق": "eshgh", "قلب": "ghalb",
        "قند": "ghand", "جمعه": "jom'e",
        "مامان جان، چای می‌خواهی؟": "māmān jān, chāy mikhāhi?",
        "مامان جون، چای می‌خوای؟": "māmān jun, chāy mikhāy?",
        // Unit 7
        "حال": "hāl", "حالا": "hālā", "طلا": "talā", "حرف": "harf", "طبیعت": "tabi'at", "صبح": "sobh",
        "باغ": "bāgh", "مرغ": "morgh", "صدا": "sedā", "صبر": "sabr", "غم": "gham",
        "صبح بخیر! حالت چطور است؟": "sobh bekheyr! hālet chetor ast?",
        "صبح بخیر! حالت چطوره؟": "sobh bekheyr! hālet chetore?",
        // Unit 8
        "غذا": "ghazā", "ضعیف": "za'if", "حاضر": "hāzer", "ذرت": "zorat", "ظهر": "zohr", "مثل": "mesl",
        "نظر": "nazar", "ثانیه": "sāniye", "ژاله": "zhāle", "مژه": "mozhe",
        "بنی‌آدم اعضای یک پیکرند": "bani-ādam a'zā-ye yek peykarand"
    ]

    public static func of(_ text: String) -> String? { latin[text] ?? Nowruz.pronunciation[text] }
}

extension Script {
    /// Letters drawn on the same base shape. Only the dots tell them apart, so they are drilled side by side.
    public static let shapeFamilies: [[Character]] = [
        ["ب", "پ", "ت", "ث"], ["ج", "چ", "ح", "خ"], ["د", "ذ"], ["ر", "ز", "ژ"], ["س", "ش"],
        ["ص", "ض"], ["ط", "ظ"], ["ع", "غ"], ["ف", "ق"], ["ک", "گ"], ["ا", "آ"]
    ]

    public static func shapeFamily(of char: Character) -> [Character] {
        shapeFamilies.first { $0.contains(char) } ?? [char]
    }
}
