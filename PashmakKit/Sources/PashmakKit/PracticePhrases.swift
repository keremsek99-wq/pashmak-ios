/// Short written examples, never new cards, lessons or speech keys.
/// A phrase becomes eligible only after the learner has read every word in it.
public struct PracticePhrase: Equatable, Sendable {
    public let text: String
    public let latin: String
    public let meaning: String
    public let meaningTR: String

    init(_ text: String, _ latin: String, _ meaning: String, _ meaningTR: String) {
        self.text = text
        self.latin = latin
        self.meaning = meaning
        self.meaningTR = meaningTR
    }

    public static let all: [PracticePhrase] = [
        // Units 1 and 2
        PracticePhrase("با بابا", "bā bābā", "with Dad", "babamla"),
        PracticePhrase("با مامان", "bā māmān", "with Mom", "annemle"),
        PracticePhrase("نامِ من", "nām-e man", "my name", "adım"),
        PracticePhrase("نانِ ما", "nān-e mā", "our bread", "ekmeğimiz"),
        PracticePhrase("بامِ ما", "bām-e mā", "our roof", "damımız"),
        PracticePhrase("مادرِ من", "mādar-e man", "my mother", "annem"),
        PracticePhrase("برادرِ او", "barādar-e u", "their brother", "onun erkek kardeşi"),
        PracticePhrase("دو مرد", "do mard", "two men", "iki adam"),
        PracticePhrase("دو بادام", "do bādām", "two almonds", "iki badem"),
        PracticePhrase("دو ماه", "do māh", "two months", "iki ay"),
        PracticePhrase("نه، مامان.", "na, māmān.", "No, Mom.", "Hayır, anne."),
        PracticePhrase("در راه", "dar rāh", "on the way", "yolda"),
        PracticePhrase("دو نامه", "do nāme", "two letters", "iki mektup"),
        PracticePhrase("هنرِ ما", "honar-e mā", "our art", "sanatımız"),

        // Units 3 and 4
        PracticePhrase("در ایران", "dar irān", "in Iran", "İran’da"),
        PracticePhrase("کارِ من", "kār-e man", "my work", "işim"),
        PracticePhrase("یک بیمار", "yek bimār", "one patient", "bir hasta"),
        PracticePhrase("کتابِ تو", "ketāb-e to", "your book", "senin kitabın"),
        PracticePhrase("شبِ تاریک", "shab-e tārik", "a dark night", "karanlık bir gece"),
        PracticePhrase("شیرِ شیرین", "shir-e shirin", "sweet milk", "tatlı süt"),
        PracticePhrase("نامِ شما", "nām-e shomā", "your name", "adınız"),
        PracticePhrase("آبِ سیب", "āb-e sib", "apple juice", "elma suyu"),
        PracticePhrase("یک سال", "yek sāl", "one year", "bir yıl"),
        PracticePhrase("شب است.", "shab ast.", "It’s nighttime.", "Gece oldu."),
        PracticePhrase("آسمانِ شب", "āsemān-e shab", "the night sky", "gece gökyüzü"),
        PracticePhrase("دوستِ من", "dust-e man", "my friend", "arkadaşım"),
        PracticePhrase("سلام، مامان!", "salām, māmān!", "Hi, Mom!", "Merhaba anne!"),
        PracticePhrase("دلِ من", "del-e man", "my heart", "gönlüm"),
        PracticePhrase("یک زن", "yek zan", "a woman", "bir kadın"),
        PracticePhrase("زبانِ ما", "zabān-e mā", "our language", "dilimiz"),
        PracticePhrase("در بازار", "dar bāzār", "at the market", "pazarda"),
        PracticePhrase("در زمستان", "dar zemestān", "in winter", "kışın"),
        PracticePhrase("دو روز", "do ruz", "two days", "iki gün"),

        // Units 5 and 6
        PracticePhrase("در خانه", "dar khāne", "at home", "evde"),
        PracticePhrase("خیلی خوب", "kheyli khub", "very good", "çok iyi"),
        PracticePhrase("خواهرِ من", "khāhar-e man", "my sister", "kız kardeşim"),
        PracticePhrase("دخترِ خاله", "dokhtar-e khāle", "my aunt’s daughter", "teyzemin kızı"),
        PracticePhrase("یک گل", "yek gol", "a flower", "bir çiçek"),
        PracticePhrase("آب می‌خواهم.", "āb mikhāham.", "I’d like some water.", "Su istiyorum."),
        PracticePhrase("پدرِ من", "pedar-e man", "my father", "babam"),
        PracticePhrase("دو پسر", "do pesar", "two boys", "iki oğlan"),
        PracticePhrase("زبانِ فارسی", "zabān-e fārsi", "the Persian language", "Farsça"),
        PracticePhrase("نان با پنیر", "nān bā panir", "bread with cheese", "peynirli ekmek"),
        PracticePhrase("برفِ زمستان", "barf-e zemestān", "winter snow", "kış karı"),
        PracticePhrase("با پدربزرگ", "bā pedarbozorg", "with Grandpa", "dedemle"),
        PracticePhrase("چای با قند", "chāy bā ghand", "tea with a sugar cube", "kesme şekerli çay"),
        PracticePhrase("عمو جان", "amu jān", "dear uncle", "amcacığım"),
        PracticePhrase("چرا نه؟", "cherā na?", "Why not?", "Neden olmasın?"),
        PracticePhrase("دو چشم", "do cheshm", "two eyes", "iki göz"),
        PracticePhrase("چه خوب!", "che khub!", "How nice!", "Ne güzel!"),
        PracticePhrase("مردِ جوان", "mard-e javān", "a young man", "genç bir adam"),
        PracticePhrase("عمه جان", "amme jān", "dear aunt", "halacığım"),
        PracticePhrase("عشقِ من", "eshgh-e man", "my love", "aşkım"),
        PracticePhrase("قلبِ من", "ghalb-e man", "my heart", "kalbim"),
        PracticePhrase("روزِ جمعه", "ruz-e jom'e", "on Friday", "cuma günü"),

        // Units 7 and 8
        PracticePhrase("حالِ خوب", "hāl-e khub", "a good mood", "iyi bir ruh hâli"),
        PracticePhrase("حالا چه؟", "hālā che?", "What now?", "Şimdi ne olacak?"),
        PracticePhrase("بازارِ طلا", "bāzār-e talā", "the gold market", "altın piyasası"),
        PracticePhrase("یک حرف", "yek harf", "one letter of the alphabet", "bir harf"),
        PracticePhrase("در طبیعت", "dar tabi'at", "in nature", "doğada"),
        PracticePhrase("صبحِ جمعه", "sobh-e jom'e", "Friday morning", "cuma sabahı"),
        PracticePhrase("در باغ", "dar bāgh", "in the garden", "bahçede"),
        PracticePhrase("یک مرغ", "yek morgh", "a chicken", "bir tavuk"),
        PracticePhrase("با صدا", "bā sedā", "with sound", "sesli"),
        PracticePhrase("با صبر", "bā sabr", "with patience", "sabırla"),
        PracticePhrase("غمِ من", "gham-e man", "my sorrow", "kederim"),
        PracticePhrase("غذا حاضر است.", "ghazā hāzer ast.", "The food is ready.", "Yemek hazır."),
        PracticePhrase("قلبِ ضعیف", "ghalb-e za'if", "a weak heart", "zayıf bir kalp"),
        PracticePhrase("ذرتِ شیرین", "zorat-e shirin", "sweet corn", "tatlı mısır"),
        PracticePhrase("ظهرِ جمعه", "zohr-e jom'e", "Friday at noon", "cuma öğlen"),
        PracticePhrase("نظرِ شما", "nazar-e shomā", "your opinion", "görüşünüz"),
        PracticePhrase("یک ثانیه", "yek sāniye", "one second", "bir saniye"),
        PracticePhrase("مثلِ ژاله", "mesl-e zhāle", "like dew", "çiy gibi"),
        PracticePhrase("یک مژه", "yek mozhe", "an eyelash", "bir kirpik"),
    ]
}
