/// A short reading in the courtyard. Prompt first, then translation and pronunciation.
/// The text keys are also the audio lookup keys. Keep Persian punctuation and half-spaces intact.
public struct ReadingPassage: Identifiable, Hashable, Sendable {
    public let id: String
    public let set: Int
    public let session: Int
    public let text: String
    public let spoken: String
    public let meaning: String
    public let meaningTR: String
    public let latin: String
    public let spokenLatin: String
    public let prompt: String
    public let promptTR: String
}

/// Sixteen sets. Sessions 1–3 are the main path, 4–7 are optional.
/// Sequence is explicit so adding another passage never renumbers saved progress.
public enum ReadingCatalog {
    public static let all: [ReadingPassage] = [tea, meeting, journey, changes, relatives, photos, errands, gathering, address, gifts, schedules, evening, market, bakery, menu, delivery].flatMap { $0 }
    public static let setCount = Set(all.map(\.set)).count

    public static func passage(_ id: String) -> ReadingPassage? {
        all.first { $0.id == id }
    }

    public static func title(for set: Int, in language: AppLanguage = .current) -> String {
        Localized.pick(title(for: set, turkish: false), title(for: set, turkish: true), in: language)
    }

    public static func title(for set: Int, turkish: Bool) -> String {
        switch set {
        case 1: return turkish ? "Çay daveti" : "An invitation to tea"
        case 2: return turkish ? "Saat ve buluşma" : "Time and place"
        case 3: return turkish ? "Yolculuk haberleri" : "Travel updates"
        case 4: return turkish ? "Plan değişikliği" : "A change of plans"
        case 5: return turkish ? "Teyzem mi, halam mı?" : "Which aunt?"
        case 6: return turkish ? "Fotoğrafın arkasında" : "On the back of a photo"
        case 7: return turkish ? "Kim ne getirecek?" : "Who’s bringing what?"
        case 8: return turkish ? "Aile buluşması" : "A family gathering"
        case 9: return turkish ? "Sana mı, size mi?" : "Forms of address"
        case 10: return turkish ? "Çiçeğin notu" : "A note with flowers"
        case 11: return turkish ? "Bugün müsait misin?" : "Are you free today?"
        case 12: return turkish ? "İki kişilik akşam" : "An evening for two"
        case 13: return turkish ? "Pazar tezgâhı" : "At the market stall"
        case 14: return turkish ? "Fırın sırası" : "At the bakery"
        case 15: return turkish ? "Menüde ne var?" : "What’s on the menu?"
        case 16: return turkish ? "Eksik paket" : "Checking a delivery"
        default: return turkish ? "Okuma" : "Reading"
        }
    }

    private static let tea: [ReadingPassage] = [
        ReadingPassage(
            id: "p01s1", set: 1, session: 1,
            text: "خاله جان، برای چای می‌آیی؟",
            spoken: "خاله جون، واسه چای میای؟",
            meaning: "Auntie, would you like to come over for tea?",
            meaningTR: "Teyzeciğim, çaya gelir misin?",
            latin: "khāle jān, barāye chāy miāyi?",
            spokenLatin: "khāle jun, vāse chāy miyāy?",
            prompt: "What is Auntie being asked to do?",
            promptTR: "Teyzeden ne yapması isteniyor?"
        ),
        ReadingPassage(
            id: "p01s4", set: 1, session: 4,
            text: "عمو جان، با بابا برای چای می‌آیی؟",
            spoken: "عمو جون، با بابا واسه چای میای؟",
            meaning: "Uncle, would you like to come over for tea with Dad?",
            meaningTR: "Amcacığım, babamla çaya gelir misin?",
            latin: "amu jān, bā bābā barāye chāy miāyi?",
            spokenLatin: "amu jun, bā bābā vāse chāy miyāy?",
            prompt: "Who is Uncle invited to come with?",
            promptTR: "Amcaya kiminle gelmesi teklif ediliyor?"
        ),
        ReadingPassage(
            id: "p01s2", set: 1, session: 2,
            text: "نه، ممنون. فقط آب می‌خواهم.",
            spoken: "نه، ممنون. فقط آب می‌خوام.",
            meaning: "No, thanks. I’d just like some water.",
            meaningTR: "Hayır, teşekkürler. Sadece su istiyorum.",
            latin: "na, mamnun. faghat āb mikhāham.",
            spokenLatin: "na, mamnun. faghat āb mikhām.",
            prompt: "What should you bring to the table?",
            promptTR: "Bu cevaba göre masaya ne getirmelisin?"
        ),
        ReadingPassage(
            id: "p01s5", set: 1, session: 5,
            text: "چای با قند می‌خواهی؟ نه، فقط چای، ممنون.",
            spoken: "چای با قند می‌خوای؟ نه، فقط چای، ممنون.",
            meaning: "Would you like a sugar cube with your tea? No, just tea, thanks.",
            meaningTR: "Çayını kesme şekerle ister misin? Hayır, sadece çay, teşekkürler.",
            latin: "chāy bā ghand mikhāhi? na, faghat chāy, mamnun.",
            spokenLatin: "chāy bā ghand mikhāy? na, faghat chāy, mamnun.",
            prompt: "What should you put on the tray?",
            promptTR: "Tepsiye ne koymalısın?"
        ),
        ReadingPassage(
            id: "p01s3", set: 1, session: 3,
            text: "نان و پنیر می‌خواهی؟ فقط نان، ممنون.",
            spoken: "نون و پنیر می‌خوای؟ فقط نون، ممنون.",
            meaning: "Would you like bread and cheese? Just bread, thanks.",
            meaningTR: "Ekmek ve peynir ister misin? Sadece ekmek, teşekkürler.",
            latin: "nān o panir mikhāhi? faghat nān, mamnun.",
            spokenLatin: "nun o panir mikhāy? faghat nun, mamnun.",
            prompt: "Which part of the offer was accepted?",
            promptTR: "Teklifin hangi kısmı kabul edildi?"
        ),
        ReadingPassage(
            id: "p01s6", set: 1, session: 6,
            text: "مامان جان، برای چای می‌آیی؟ نه، ممنون.",
            spoken: "مامان جون، واسه چای میای؟ نه، ممنون.",
            meaning: "Mom, would you like to come over for tea? No, thanks.",
            meaningTR: "Anneciğim, çaya gelir misin? Hayır, teşekkürler.",
            latin: "māmān jān, barāye chāy miāyi? na, mamnun.",
            spokenLatin: "māmān jun, vāse chāy miyāy? na, mamnun.",
            prompt: "What does Mom’s reply mean?",
            promptTR: "Annenin cevabı ne anlama geliyor?"
        ),
        ReadingPassage(
            id: "p01s7", set: 1, session: 7,
            text: "آب و شیر می‌خواهی؟ فقط شیر، ممنون.",
            spoken: "آب و شیر می‌خوای؟ فقط شیر، ممنون.",
            meaning: "Would you like water and milk? Just milk, thanks.",
            meaningTR: "Su ve süt ister misin? Sadece süt, teşekkürler.",
            latin: "āb o shir mikhāhi? faghat shir, mamnun.",
            spokenLatin: "āb o shir mikhāy? faghat shir, mamnun.",
            prompt: "What does the person answering want?",
            promptTR: "Cevap veren kişi ne istiyor?"
        ),
    ]

    private static let meeting: [ReadingPassage] = [
        ReadingPassage(
            id: "p02s1", set: 2, session: 1,
            text: "جمعه ساعت چند می‌آیی؟",
            spoken: "جمعه ساعت چند میای؟",
            meaning: "What time are you coming on Friday?",
            meaningTR: "Cuma günü saat kaçta geliyorsun?",
            latin: "jom'e sā'at-e chand miāyi?",
            spokenLatin: "jom'e sā'at-e chand miyāy?",
            prompt: "What does the sender want to know?",
            promptTR: "Mesajı yazan neyi öğrenmek istiyor?"
        ),
        ReadingPassage(
            id: "p02s4", set: 2, session: 4,
            text: "بابا جان، جمعه ساعت چند با مامان می‌آیی؟",
            spoken: "بابا جون، جمعه ساعت چند با مامان میای؟",
            meaning: "Dad, what time are you and Mom coming on Friday?",
            meaningTR: "Babacığım, cuma günü annemle saat kaçta geliyorsun?",
            latin: "bābā jān, jom'e sā'at-e chand bā māmān miāyi?",
            spokenLatin: "bābā jun, jom'e sā'at-e chand bā māmān miyāy?",
            prompt: "What information is Dad being asked for?",
            promptTR: "Babadan hangi bilgi bekleniyor?"
        ),
        ReadingPassage(
            id: "p02s2", set: 2, session: 2,
            text: "ساعت دو به بازار می‌آیم.",
            spoken: "ساعت دو میام بازار.",
            meaning: "I’m coming to the market at two.",
            meaningTR: "Saat ikide pazara geliyorum.",
            latin: "sā'at-e do be bāzār miāyam.",
            spokenLatin: "sā'at-e do miyām bāzār.",
            prompt: "Where and when should you expect this person?",
            promptTR: "Bu kişiyi nerede, saat kaçta beklemelisin?"
        ),
        ReadingPassage(
            id: "p02s5", set: 2, session: 5,
            text: "ساعت یک به باغ می‌آیم.",
            spoken: "ساعت یک میام باغ.",
            meaning: "I’m coming to the garden at one.",
            meaningTR: "Saat birde bahçeye geliyorum.",
            latin: "sā'at-e yek be bāgh miāyam.",
            spokenLatin: "sā'at-e yek miyām bāgh.",
            prompt: "When and where should you meet this person?",
            promptTR: "Gelen kişiyi ne zaman, nerede karşılamalısın?"
        ),
        ReadingPassage(
            id: "p02s3", set: 2, session: 3,
            text: "جمعه ساعت یک برای چای به خانه می‌آیی؟",
            spoken: "جمعه ساعت یک واسه چای میای خونه؟",
            meaning: "Would you like to come over to our place for tea at one on Friday?",
            meaningTR: "Cuma günü saat birde bize çay içmeye gelir misin?",
            latin: "jom'e sā'at-e yek barāye chāy be khāne miāyi?",
            spokenLatin: "jom'e sā'at-e yek vāse chāy miyāy khune?",
            prompt: "If you accept the invitation, where and when will you go on Friday?",
            promptTR: "Cuma günkü daveti kabul edersen nereye, saat kaçta gidersin?"
        ),
        ReadingPassage(
            id: "p02s6", set: 2, session: 6,
            text: "برای چای به خانه می‌آیی؟ جمعه ساعت دو می‌آیم.",
            spoken: "واسه چای میای خونه؟ جمعه ساعت دو میام.",
            meaning: "Would you like to come over for tea? I’ll come at two on Friday.",
            meaningTR: "Bize çay içmeye gelir misin? Cuma günü saat ikide geliyorum.",
            latin: "barāye chāy be khāne miāyi? jom'e sā'at-e do miāyam.",
            spokenLatin: "vāse chāy miyāy khune? jom'e sā'at-e do miyām.",
            prompt: "How does the guest respond?",
            promptTR: "Davet edilen kişi nasıl yanıt veriyor?"
        ),
        ReadingPassage(
            id: "p02s7", set: 2, session: 7,
            text: "جمعه ساعت یک با بابا به بازار می‌آیم.",
            spoken: "جمعه ساعت یک با بابا میام بازار.",
            meaning: "I’m coming to the market with Dad at one on Friday.",
            meaningTR: "Cuma günü saat birde babamla pazara geliyorum.",
            latin: "jom'e sā'at-e yek bā bābā be bāzār miāyam.",
            spokenLatin: "jom'e sā'at-e yek bā bābā miyām bāzār.",
            prompt: "Who is coming with the sender, where and when?",
            promptTR: "Mesajı yazan kiminle, nereye, ne zaman geliyor?"
        ),
    ]

    private static let journey: [ReadingPassage] = [
        ReadingPassage(
            id: "p03s1", set: 3, session: 1,
            text: "هنوز در راه هستم.",
            spoken: "هنوز تو راهم.",
            meaning: "I’m still on my way.",
            meaningTR: "Hâlâ yoldayım.",
            latin: "hanuz dar rāh hastam.",
            spokenLatin: "hanuz tu rāham.",
            prompt: "Where is the sender now?",
            promptTR: "Mesajı yazan kişi şu an ne durumda?"
        ),
        ReadingPassage(
            id: "p03s4", set: 3, session: 4,
            text: "مامان هنوز در راه است.",
            spoken: "مامان هنوز تو راهه.",
            meaning: "Mom is still on her way.",
            meaningTR: "Annem hâlâ yolda.",
            latin: "māmān hanuz dar rāh ast.",
            spokenLatin: "māmān hanuz tu rāhe.",
            prompt: "Who is still on the way?",
            promptTR: "Yolculuğu süren kişi kim?"
        ),
        ReadingPassage(
            id: "p03s2", set: 3, session: 2,
            text: "همین حالا به خانه رسیدم.",
            spoken: "همین الان رسیدم خونه.",
            meaning: "I just got home.",
            meaningTR: "Eve az önce vardım.",
            latin: "hamin hālā be khāne residam.",
            spokenLatin: "hamin alān residam khune.",
            prompt: "What news does the sender have?",
            promptTR: "Mesajı yazan nasıl bir haber veriyor?"
        ),
        ReadingPassage(
            id: "p03s5", set: 3, session: 5,
            text: "همین حالا با مامان به باغ رسیدم.",
            spoken: "همین الان با مامان رسیدم باغ.",
            meaning: "Mom and I just got to the garden.",
            meaningTR: "Annemle bahçeye az önce vardım.",
            latin: "hamin hālā bā māmān be bāgh residam.",
            spokenLatin: "hamin alān bā māmān residam bāgh.",
            prompt: "Where are the sender and their mother now?",
            promptTR: "Mesajı yazan kişiyle annesi şu anda nerede?"
        ),
        ReadingPassage(
            id: "p03s3", set: 3, session: 3,
            text: "من به بازار رسیدم. بابا هنوز در راه است.",
            spoken: "من رسیدم بازار. بابا هنوز تو راهه.",
            meaning: "I’ve reached the market. Dad is still on his way.",
            meaningTR: "Ben pazara vardım. Babam hâlâ yolda.",
            latin: "man be bāzār residam. bābā hanuz dar rāh ast.",
            spokenLatin: "man residam bāzār. bābā hanuz tu rāhe.",
            prompt: "Who has reached the market?",
            promptTR: "Şu an pazara kim ulaşmış?"
        ),
        ReadingPassage(
            id: "p03s6", set: 3, session: 6,
            text: "بابا به خانه رسید. من هنوز در راهم.",
            spoken: "بابا رسید خونه. من هنوز تو راهم.",
            meaning: "Dad got home. I’m still on my way.",
            meaningTR: "Babam eve vardı. Ben hâlâ yoldayım.",
            latin: "bābā be khāne resid. man hanuz dar rāham.",
            spokenLatin: "bābā resid khune. man hanuz tu rāham.",
            prompt: "Who is home and who is still on the way?",
            promptTR: "Kim eve vardı, kim hâlâ yolda?"
        ),
        ReadingPassage(
            id: "p03s7", set: 3, session: 7,
            text: "با بابا به خانه رسیدم. خاله هنوز در راه است.",
            spoken: "با بابا رسیدم خونه. خاله هنوز تو راهه.",
            meaning: "Dad and I got home. My aunt is still on her way.",
            meaningTR: "Babamla eve vardım. Teyzem hâlâ yolda.",
            latin: "bā bābā be khāne residam. khāle hanuz dar rāh ast.",
            spokenLatin: "bā bābā residam khune. khāle hanuz tu rāhe.",
            prompt: "Who hasn’t arrived home yet?",
            promptTR: "Eve henüz ulaşmayan kim?"
        ),
    ]

    private static let changes: [ReadingPassage] = [
        ReadingPassage(
            id: "p04s1", set: 4, session: 1,
            text: "مامان جان، امروز نمی‌توانم بیایم. فردا چطور است؟",
            spoken: "مامان جون، امروز نمی‌تونم بیام. فردا چطوره؟",
            meaning: "Mom, I can’t come today. How about tomorrow?",
            meaningTR: "Anneciğim, bugün gelemem. Yarın nasıl olur?",
            latin: "māmān jān, emruz nemitavānam biyāyam. fardā chetor ast?",
            spokenLatin: "māmān jun, emruz nemitunam biyām. fardā chetore?",
            prompt: "What does the sender suggest?",
            promptTR: "Mesajı yazan kişi ne öneriyor?"
        ),
        ReadingPassage(
            id: "p04s4", set: 4, session: 4,
            text: "بابا جان، امروز نمی‌توانم بیایم. جمعه چطور است؟",
            spoken: "بابا جون، امروز نمی‌تونم بیام. جمعه چطوره؟",
            meaning: "Dad, I can’t come today. How about Friday?",
            meaningTR: "Babacığım, bugün gelemem. Cuma nasıl olur?",
            latin: "bābā jān, emruz nemitavānam biyāyam. jom'e chetor ast?",
            spokenLatin: "bābā jun, emruz nemitunam biyām. jom'e chetore?",
            prompt: "What is the sender asking Dad?",
            promptTR: "Mesajı yazan kişi babasına ne soruyor?"
        ),
        ReadingPassage(
            id: "p04s2", set: 4, session: 2,
            text: "به‌جای ساعت یک، ساعت دو می‌آیم.",
            spoken: "به‌جای ساعت یک، ساعت دو میام.",
            meaning: "I’ll come at two instead of one.",
            meaningTR: "Saat bir yerine ikide geliyorum.",
            latin: "be jāye sā'at-e yek, sā'at-e do miāyam.",
            spokenLatin: "be jāye sā'at-e yek, sā'at-e do miyām.",
            prompt: "What should you change on the calendar?",
            promptTR: "Takvimde hangi değişikliği yapmalısın?"
        ),
        ReadingPassage(
            id: "p04s5", set: 4, session: 5,
            text: "به‌جای بازار، به خانه می‌آیم.",
            spoken: "به‌جای بازار، میام خونه.",
            meaning: "I’m coming home instead of going to the market.",
            meaningTR: "Pazara gitmek yerine eve geliyorum.",
            latin: "be jāye bāzār, be khāne miāyam.",
            spokenLatin: "be jāye bāzār, miyām khune.",
            prompt: "Where is the sender going now?",
            promptTR: "Yeni plana göre nereye geliyor?"
        ),
        ReadingPassage(
            id: "p04s3", set: 4, session: 3,
            text: "به‌جای امروز، فردا ساعت یک برای چای می‌آیی؟",
            spoken: "به‌جای امروز، فردا ساعت یک واسه چای میای؟",
            meaning: "Would you like to come for tea at one tomorrow instead of today?",
            meaningTR: "Bugün yerine yarın saat birde çaya gelir misin?",
            latin: "be jāye emruz, fardā sā'at-e yek barāye chāy miāyi?",
            spokenLatin: "be jāye emruz, fardā sā'at-e yek vāse chāy miyāy?",
            prompt: "When is tea proposed? Is the plan confirmed?",
            promptTR: "Çay için hangi gün ve saat öneriliyor? Plan kesinleşmiş mi?"
        ),
        ReadingPassage(
            id: "p04s6", set: 4, session: 6,
            text: "به‌جای چای، آب می‌خواهم.",
            spoken: "به‌جای چای، آب می‌خوام.",
            meaning: "I’d like water instead of tea.",
            meaningTR: "Çay yerine su istiyorum.",
            latin: "be jāye chāy, āb mikhāham.",
            spokenLatin: "be jāye chāy, āb mikhām.",
            prompt: "Which drink should you bring to the table?",
            promptTR: "Masaya hangi içeceği götürmelisin?"
        ),
        ReadingPassage(
            id: "p04s7", set: 4, session: 7,
            text: "فردا به‌جای ساعت دو، ساعت یک به بازار می‌آیم.",
            spoken: "فردا به‌جای ساعت دو، ساعت یک میام بازار.",
            meaning: "Tomorrow I’ll come to the market at one instead of two.",
            meaningTR: "Yarın saat iki yerine birde pazara geliyorum.",
            latin: "fardā be jāye sā'at-e do, sā'at-e yek be bāzār miāyam.",
            spokenLatin: "fardā be jāye sā'at-e do, sā'at-e yek miyām bāzār.",
            prompt: "Where and at what time is tomorrow’s meeting now?",
            promptTR: "Yarınki buluşmanın yeri ve yeni saati ne?"
        ),
    ]

    private static let relatives: [ReadingPassage] = [
        ReadingPassage(
            id: "p05s1", set: 5, session: 1,
            text: "خاله با مامان به خانه می‌آید.",
            spoken: "خاله با مامان میاد خونه.",
            meaning: "My aunt is coming home with Mom.",
            meaningTR: "Teyzem annemle eve geliyor.",
            latin: "khāle bā māmān be khāne miāyad.",
            spokenLatin: "khāle bā māmān miyād khune.",
            prompt: "Who’s coming home with Mom?",
            promptTR: "Annemle birlikte eve kim geliyor?"
        ),
        ReadingPassage(
            id: "p05s4", set: 5, session: 4,
            text: "خاله جان، مامان هم با شما می‌آید؟",
            spoken: "خاله جون، مامان هم با شما میاد؟",
            meaning: "Auntie, is Mom coming with you too?",
            meaningTR: "Teyzeciğim, annem de sizinle geliyor mu?",
            latin: "khāle jān, māmān ham bā shomā miāyad?",
            spokenLatin: "khāle jun, māmān ham bā shomā miyād?",
            prompt: "Whose plans does the sender ask Auntie about?",
            promptTR: "Teyzeye kimin gelip gelmeyeceği soruluyor?"
        ),
        ReadingPassage(
            id: "p05s2", set: 5, session: 2,
            text: "عمه در باغ منتظر ماست.",
            spoken: "عمه تو باغ منتظرمونه.",
            meaning: "My aunt on Dad’s side is waiting for us in the garden.",
            meaningTR: "Halam bahçede bizi bekliyor.",
            latin: "amme dar bāgh montazer-e māst.",
            spokenLatin: "amme tu bāgh montazeremune.",
            prompt: "Where should you go to meet Dad’s sister?",
            promptTR: "Babanın kız kardeşiyle buluşmak için nereye gitmelisin?"
        ),
        ReadingPassage(
            id: "p05s5", set: 5, session: 5,
            text: "بابا با عمه از بازار می‌آید.",
            spoken: "بابا با عمه از بازار میاد.",
            meaning: "Dad is coming back from the market with his sister.",
            meaningTR: "Babam halamla pazardan geliyor.",
            latin: "bābā bā amme az bāzār miāyad.",
            spokenLatin: "bābā bā amme az bāzār miyād.",
            prompt: "Which relative is coming back with Dad?",
            promptTR: "Babam hangi akrabamla birlikte dönüyor?"
        ),
        ReadingPassage(
            id: "p05s3", set: 5, session: 3,
            text: "جمعه برای چای به خانه عمه می‌آیی؟",
            spoken: "جمعه واسه چای میای خونه‌ی عمه؟",
            meaning: "Will you come to my paternal aunt’s for tea on Friday?",
            meaningTR: "Cuma günü halamın evine çaya gelir misin?",
            latin: "jom'e barāye chāy be khāne-ye amme miāyi?",
            spokenLatin: "jom'e vāse chāy miyāy khune-ye amme?",
            prompt: "Whose home is the gathering at?",
            promptTR: "Buluşma kimin evinde?"
        ),
        ReadingPassage(
            id: "p05s6", set: 5, session: 6,
            text: "خاله جان، این بار به خانه ما می‌آیی؟",
            spoken: "خاله جون، این بار میای خونه‌ی ما؟",
            meaning: "Auntie, will you come to our place this time?",
            meaningTR: "Teyzeciğim, bu kez bize gelir misin?",
            latin: "khāle jān, in bār be khāne-ye mā miāyi?",
            spokenLatin: "khāle jun, in bār miyāy khune-ye mā?",
            prompt: "Who would be hosting this visit?",
            promptTR: "Bu kez kim ev sahibi olacak?"
        ),
        ReadingPassage(
            id: "p05s7", set: 5, session: 7,
            text: "عمه هنوز در راه است. خاله در باغ منتظر ماست.",
            spoken: "عمه هنوز تو راهه. خاله تو باغ منتظرمونه.",
            meaning: "Dad’s sister is still on her way. Mom’s sister is waiting for us in the garden.",
            meaningTR: "Halam hâlâ yolda. Teyzem bahçede bizi bekliyor.",
            latin: "amme hanuz dar rāh ast. khāle dar bāgh montazer-e māst.",
            spokenLatin: "amme hanuz tu rāhe. khāle tu bāgh montazeremune.",
            prompt: "Which aunt will you find in the garden right now?",
            promptTR: "Şimdi bahçeye gidersen hangi akrabayı bulursun?"
        ),
    ]

    private static let photos: [ReadingPassage] = [
        ReadingPassage(
            id: "p06s1", set: 6, session: 1,
            text: "در این عکس، من و خواهرم کنار هم هستیم.",
            spoken: "تو این عکس، من و خواهرم کنار همیم.",
            meaning: "My sister and I are next to each other in this photo.",
            meaningTR: "Bu fotoğrafta kız kardeşimle yan yanayız.",
            latin: "dar in aks, man o khāharam kenār-e ham hastim.",
            spokenLatin: "tu in aks, man o khāharam kenār-e hamim.",
            prompt: "Who is next to the person who wrote this caption?",
            promptTR: "Fotoğraf notunu yazan kişinin yanında kim var?"
        ),
        ReadingPassage(
            id: "p06s4", set: 6, session: 4,
            text: "برادرم این عکس را در باغ گرفت.",
            spoken: "داداشم این عکسو تو باغ گرفت.",
            meaning: "My brother took this photo in the garden.",
            meaningTR: "Bu fotoğrafı bahçede erkek kardeşim çekti.",
            latin: "barādaram in aks rā dar bāgh gereft.",
            spokenLatin: "dādāsham in akso tu bāgh gereft.",
            prompt: "Who was behind the camera?",
            promptTR: "Fotoğrafı kim çekti?"
        ),
        ReadingPassage(
            id: "p06s2", set: 6, session: 2,
            text: "در این عکس، مادرم کنار خواهرش است.",
            spoken: "تو این عکس، مامانم کنار خواهرشه.",
            meaning: "In this photo, my mother is next to her sister.",
            meaningTR: "Bu fotoğrafta annem kendi kız kardeşinin yanında.",
            latin: "dar in aks, mādaram kenār-e khāharash ast.",
            spokenLatin: "tu in aks, māmānam kenār-e khāhareshe.",
            prompt: "Whose mother appears in the photo?",
            promptTR: "Fotoğrafta kimin annesi var?"
        ),
        ReadingPassage(
            id: "p06s5", set: 6, session: 5,
            text: "این عکس مادر من است یا مادر تو؟",
            spoken: "این عکس مامان منه یا مامان تو؟",
            meaning: "Is this a photo of my mom or yours?",
            meaningTR: "Bu, benim annemin mi yoksa senin annenin mi fotoğrafı?",
            latin: "in aks-e mādar-e man ast yā mādar-e to?",
            spokenLatin: "in aks-e māmān-e mane yā māmān-e to?",
            prompt: "What is the writer unsure about?",
            promptTR: "Notu yazan kişi neyden emin değil?"
        ),
        ReadingPassage(
            id: "p06s3", set: 6, session: 3,
            text: "این عکس دختر و پسر خواهرم است.",
            spoken: "این عکس دختر و پسر خواهرمه.",
            meaning: "This is a photo of my sister’s daughter and son.",
            meaningTR: "Bu, kız kardeşimin kızıyla oğlunun fotoğrafı.",
            latin: "in aks-e dokhtar o pesar-e khāharam ast.",
            spokenLatin: "in aks-e dokhtar o pesar-e khāharame.",
            prompt: "Whose children are in this picture?",
            promptTR: "Fotoğraftaki iki çocuk kimin?"
        ),
        ReadingPassage(
            id: "p06s6", set: 6, session: 6,
            text: "برادرم با دخترش در باغ است.",
            spoken: "داداشم با دخترش تو باغه.",
            meaning: "My brother is in the garden with his daughter.",
            meaningTR: "Erkek kardeşim kızıyla bahçede.",
            latin: "barādaram bā dokhtarash dar bāgh ast.",
            spokenLatin: "dādāsham bā dokhtaresh tu bāghe.",
            prompt: "Who is in the garden with the writer’s brother?",
            promptTR: "Notu yazan kişinin erkek kardeşi bahçede kiminle?"
        ),
        ReadingPassage(
            id: "p06s7", set: 6, session: 7,
            text: "این عکس پسر عمه با خواهرش است.",
            spoken: "این عکس پسر عمه با خواهرشه.",
            meaning: "This is a photo of my paternal aunt’s son with his sister.",
            meaningTR: "Bu, halamın oğluyla onun kız kardeşinin fotoğrafı.",
            latin: "in aks-e pesar-e amme bā khāharash ast.",
            spokenLatin: "in aks-e pesar-e amme bā khāhareshe.",
            prompt: "How are the two people in the photo related to the writer?",
            promptTR: "Fotoğraftaki iki kişi notu yazan kişinin nesi oluyor?"
        ),
    ]

    private static let errands: [ReadingPassage] = [
        ReadingPassage(
            id: "p07s1", set: 7, session: 1,
            text: "بابا نان می‌آورد. چه کسی پنیر می‌آورد؟",
            spoken: "بابا نون میاره. کی پنیر میاره؟",
            meaning: "Dad’s bringing bread. Who’s bringing cheese?",
            meaningTR: "Babam ekmek getirecek. Peyniri kim getirecek?",
            latin: "bābā nān miāvarad. che kasi panir miāvarad?",
            spokenLatin: "bābā nun miyāre. ki panir miyāre?",
            prompt: "Whose name goes next to bread on the list?",
            promptTR: "Sofra listesinde ekmeğin yanına kimin adını yazarsın?"
        ),
        ReadingPassage(
            id: "p07s4", set: 7, session: 4,
            text: "خواهرم برای صبحانه شیر و نان می‌آورد.",
            spoken: "خواهرم واسه صبحونه شیر و نون میاره.",
            meaning: "My sister’s bringing milk and bread for breakfast.",
            meaningTR: "Kız kardeşim kahvaltıya süt ve ekmek getirecek.",
            latin: "khāharam barāye sobhāne shir o nān miāvarad.",
            spokenLatin: "khāharam vāse sobhune shir o nun miyāre.",
            prompt: "Which two things can you cross off the shopping list?",
            promptTR: "Alışveriş listesinden hangi iki şeyi çıkarabilirsin?"
        ),
        ReadingPassage(
            id: "p07s2", set: 7, session: 2,
            text: "به‌جای مامان، من سیب می‌آورم.",
            spoken: "به‌جای مامان، من سیب میارم.",
            meaning: "I’ll bring the apples instead of Mom.",
            meaningTR: "Annemin yerine elmaları ben getireceğim.",
            latin: "be jāye māmān, man sib miāvaram.",
            spokenLatin: "be jāye māmān, man sib miyāram.",
            prompt: "Who’s responsible for the apples now?",
            promptTR: "Elmayı getirme işini şimdi kim üstlendi?"
        ),
        ReadingPassage(
            id: "p07s5", set: 7, session: 5,
            text: "برادرم به‌جای سیب، بادام می‌آورد.",
            spoken: "داداشم به‌جای سیب، بادوم میاره.",
            meaning: "My brother’s bringing almonds instead of apples.",
            meaningTR: "Erkek kardeşim elma yerine badem getirecek.",
            latin: "barādaram be jāye sib, bādām miāvarad.",
            spokenLatin: "dādāsham be jāye sib, bādum miyāre.",
            prompt: "What should you expect the sender’s brother to bring?",
            promptTR: "Mesajı yazanın erkek kardeşi ne getirecek?"
        ),
        ReadingPassage(
            id: "p07s3", set: 7, session: 3,
            text: "من نان و پنیر می‌آورم. چه کسی آب می‌آورد؟",
            spoken: "من نون و پنیر میارم. کی آب میاره؟",
            meaning: "I’ll bring bread and cheese. Who’s bringing water?",
            meaningTR: "Ekmekle peyniri ben getireceğim. Suyu kim getirecek?",
            latin: "man nān o panir miāvaram. che kasi āb miāvarad?",
            spokenLatin: "man nun o panir miyāram. ki āb miyāre?",
            prompt: "What does the family still need someone to bring?",
            promptTR: "Aile hangi malzemeyi getirecek birini arıyor?"
        ),
        ReadingPassage(
            id: "p07s6", set: 7, session: 6,
            text: "آب را من می‌آورم. تو فقط چای بیاور.",
            spoken: "آب رو من میارم. تو فقط چای بیار.",
            meaning: "I’ll bring the water. You just bring tea.",
            meaningTR: "Suyu ben getireceğim. Sen sadece çay getir.",
            latin: "āb rā man miāvaram. to faghat chāy biyāvar.",
            spokenLatin: "āb ro man miyāram. to faghat chāy biyār.",
            prompt: "What are you being asked to bring?",
            promptTR: "Senden ne getirmen isteniyor?"
        ),
        ReadingPassage(
            id: "p07s7", set: 7, session: 7,
            text: "به‌جای بابا، عمه نان می‌آورد. من پنیر می‌آورم.",
            spoken: "به‌جای بابا، عمه نون میاره. من پنیر میارم.",
            meaning: "My aunt on Dad’s side will bring the bread instead of Dad. I’ll bring the cheese.",
            meaningTR: "Babamın yerine halam ekmek getirecek. Peyniri ben getireceğim.",
            latin: "be jāye bābā, amme nān miāvarad. man panir miāvaram.",
            spokenLatin: "be jāye bābā, amme nun miyāre. man panir miyāram.",
            prompt: "Who’s bringing the bread and who’s bringing the cheese now?",
            promptTR: "Son plana göre ekmeği kim, peyniri kim getirecek?"
        ),
    ]

    private static let gathering: [ReadingPassage] = [
        ReadingPassage(
            id: "p08s1", set: 8, session: 1,
            text: "جمعه ساعت دو در باغ مهمان پدربزرگ هستیم.",
            spoken: "جمعه ساعت دو تو باغ مهمون بابابزرگیم.",
            meaning: "Grandpa’s hosting us in the garden at two on Friday.",
            meaningTR: "Cuma günü saat ikide bahçede dedemin misafiriyiz.",
            latin: "jom'e sā'at-e do dar bāgh mehmān-e pedarbozorg hastim.",
            spokenLatin: "jom'e sā'at-e do tu bāgh mehmun-e bābābozorgim.",
            prompt: "Who’s hosting the gathering and at what time?",
            promptTR: "Buluşmada ev sahibi kim, saat kaçta toplanılıyor?"
        ),
        ReadingPassage(
            id: "p08s4", set: 8, session: 4,
            text: "خاله جان، ساعت چند به باغ پدربزرگ می‌رسی؟",
            spoken: "خاله جون، ساعت چند می‌رسی باغ بابابزرگ؟",
            meaning: "Auntie, what time will you get to Grandpa’s garden?",
            meaningTR: "Teyzeciğim, dedemin bahçesine saat kaçta varacaksın?",
            latin: "khāle jān, sā'at-e chand be bāgh-e pedarbozorg miresi?",
            spokenLatin: "khāle jun, sā'at-e chand miresi bāgh-e bābābozorg?",
            prompt: "Whose arrival time is the sender asking about?",
            promptTR: "Mesajı yazan kimin varış saatini soruyor?"
        ),
        ReadingPassage(
            id: "p08s2", set: 8, session: 2,
            text: "عمو به باغ رسید. عمه هنوز نمی‌تواند بیاید.",
            spoken: "عمو رسید باغ. عمه هنوز نمی‌تونه بیاد.",
            meaning: "Uncle has arrived at the garden. Dad’s sister still can’t come.",
            meaningTR: "Amcam bahçeye vardı. Halam hâlâ gelemiyor.",
            latin: "amu be bāgh resid. amme hanuz nemitavānad biyāyad.",
            spokenLatin: "amu resid bāgh. amme hanuz nemitune biyād.",
            prompt: "Which of Dad’s siblings can’t come yet?",
            promptTR: "Babanın kardeşlerinden hangisi henüz gelemiyor?"
        ),
        ReadingPassage(
            id: "p08s5", set: 8, session: 5,
            text: "مامان در خانه منتظر ماست. من با بابا در راهم.",
            spoken: "مامان تو خونه منتظرمونه. من با بابا تو راهم.",
            meaning: "Mom’s waiting for us at home. I’m on my way with Dad.",
            meaningTR: "Annem evde bizi bekliyor. Ben babamla yoldayım.",
            latin: "māmān dar khāne montazer-e māst. man bā bābā dar rāham.",
            spokenLatin: "māmān tu khune montazeremune. man bā bābā tu rāham.",
            prompt: "Where is Mom waiting?",
            promptTR: "Anne nerede bekliyor?"
        ),
        ReadingPassage(
            id: "p08s3", set: 8, session: 3,
            text: "عمه نمی‌تواند بیاید. به‌جای عمه، عمو سیب می‌آورد.",
            spoken: "عمه نمی‌تونه بیاد. به‌جای عمه، عمو سیب میاره.",
            meaning: "Dad’s sister can’t come. His brother will bring the apples in her place.",
            meaningTR: "Halam gelemiyor. Onun yerine amcam elma getirecek.",
            latin: "amme nemitavānad biyāyad. be jāye amme, amu sib miāvarad.",
            spokenLatin: "amme nemitune biyād. be jāye amme, amu sib miyāre.",
            prompt: "Who’s bringing what after the change of plans?",
            promptTR: "Plan değişince hangi akraba ne getirecek?"
        ),
        ReadingPassage(
            id: "p08s6", set: 8, session: 6,
            text: "پدربزرگ در باغ سیب دارد. فقط نان بیاور.",
            spoken: "بابابزرگ تو باغ سیب داره. فقط نون بیار.",
            meaning: "Grandpa has apples in the garden. Just bring bread.",
            meaningTR: "Dedemin bahçesinde elma var. Sadece ekmek getir.",
            latin: "pedarbozorg dar bāgh sib dārad. faghat nān biyāvar.",
            spokenLatin: "bābābozorg tu bāgh sib dāre. faghat nun biyār.",
            prompt: "What’s the one thing you need to take to the garden?",
            promptTR: "Bahçeye götürmen gereken tek şey ne?"
        ),
        ReadingPassage(
            id: "p08s7", set: 8, session: 7,
            text: "به‌جای خاله، خواهرم چای می‌آورد. خاله آب می‌آورد.",
            spoken: "به‌جای خاله، خواهرم چای میاره. خاله آب میاره.",
            meaning: "My sister’s bringing tea instead of my aunt. My aunt’s bringing water.",
            meaningTR: "Teyzemin yerine kız kardeşim çay getirecek. Teyzem su getirecek.",
            latin: "be jāye khāle, khāharam chāy miāvarad. khāle āb miāvarad.",
            spokenLatin: "be jāye khāle, khāharam chāy miyāre. khāle āb miyāre.",
            prompt: "Which drink will each person bring to the gathering?",
            promptTR: "Buluşmaya hangi içeceği kim getirecek?"
        ),
    ]

    private static let address: [ReadingPassage] = [
        ReadingPassage(
            id: "p09s1", set: 9, session: 1,
            text: "سلام استاد، شما جمعه برای چای می‌آیید؟",
            spoken: "سلام استاد، شما جمعه واسه چای میاین؟",
            meaning: "Hello, Professor. Will you join us for tea on Friday?",
            meaningTR: "Merhaba hocam, siz cuma günü çaya gelir misiniz?",
            latin: "salām ostād, shomā jom'e barāye chāy miāyid?",
            spokenLatin: "salām ostād, shomā jom'e vāse chāy miyāyn?",
            prompt: "Is the writer addressing the professor casually or respectfully?",
            promptTR: "Hocaya “sen” diye mi, “siz” diye mi hitap ediliyor?"
        ),
        ReadingPassage(
            id: "p09s4", set: 9, session: 4,
            text: "سلام، شما دو نفر هم می‌آیید؟",
            spoken: "سلام، شما دوتا هم میاین؟",
            meaning: "Hi, are you two coming as well?",
            meaningTR: "Merhaba, siz ikiniz de geliyor musunuz?",
            latin: "salām, shomā do nafar ham miāyid?",
            spokenLatin: "salām, shomā dotā ham miyāyn?",
            prompt: "How many places should you set aside if they say yes?",
            promptTR: "Olumlu cevap verirlerse kaç kişilik yer ayırmalısın?"
        ),
        ReadingPassage(
            id: "p09s2", set: 9, session: 2,
            text: "سلام، تو جمعه برای چای می‌آیی؟",
            spoken: "سلام، تو جمعه واسه چای میای؟",
            meaning: "Hi, are you coming over for tea on Friday?",
            meaningTR: "Selam, sen cuma günü çaya geliyor musun?",
            latin: "salām, to jom'e barāye chāy miāyi?",
            spokenLatin: "salām, to jom'e vāse chāy miyāy?",
            prompt: "Would this wording suit a close friend you’re on familiar terms with?",
            promptTR: "Bu davet, senli benli olduğun bir arkadaşa uygun mu?"
        ),
        ReadingPassage(
            id: "p09s5", set: 9, session: 5,
            text: "عزیزم، برای چای وقت داری؟",
            spoken: "عزیزم، واسه چای وقت داری؟",
            meaning: "Darling, do you have time for tea?",
            meaningTR: "Canım, çay içmeye vaktin var mı?",
            latin: "azizam, barāye chāy vaght dāri?",
            spokenLatin: "azizam, vāse chāy vaght dāri?",
            prompt: "What are you being asked to make time for?",
            promptTR: "Ne için vakit ayırman isteniyor?"
        ),
        ReadingPassage(
            id: "p09s3", set: 9, session: 3,
            text: "استاد، شما فردا هم به باغ می‌آیید؟",
            spoken: "استاد، شما فردا هم میاین باغ؟",
            meaning: "Professor, will you be coming to the garden tomorrow as well?",
            meaningTR: "Hocam, siz yarın da bahçeye gelecek misiniz?",
            latin: "ostād, shomā fardā ham be bāgh miāyid?",
            spokenLatin: "ostād, shomā fardā ham miyāyn bāgh?",
            prompt: "Which pronoun would you keep to address this one guest politely?",
            promptTR: "Tek bir konuğa saygıyla seslenmek için hangi zamiri kullanırsın?"
        ),
        ReadingPassage(
            id: "p09s6", set: 9, session: 6,
            text: "استاد، ساعت دو برای شما خوب است؟",
            spoken: "استاد، ساعت دو براتون خوبه؟",
            meaning: "Professor, would two o’clock work for you?",
            meaningTR: "Hocam, saat iki sizin için uygun mu?",
            latin: "ostād, sā'at-e do barāye shomā khub ast?",
            spokenLatin: "ostād, sā'at-e do barātun khube?",
            prompt: "What time should you check before replying?",
            promptTR: "Yanıt vermeden önce hangi saatte boş olup olmadığına bakmalısın?"
        ),
        ReadingPassage(
            id: "p09s7", set: 9, session: 7,
            text: "سلام، تو با من می‌آیی؟ استاد هم می‌آید.",
            spoken: "سلام، تو با من میای؟ استاد هم میاد.",
            meaning: "Hi, are you coming with me? The professor is coming too.",
            meaningTR: "Selam, sen benimle geliyor musun? Hoca da geliyor.",
            latin: "salām, to bā man miāyi? ostād ham miāyad.",
            spokenLatin: "salām, to bā man miyāy? ostād ham miyād.",
            prompt: "Whose answer is still needed, yours or the professor’s?",
            promptTR: "Kimin yanıtı bekleniyor, senin mi hocanın mı?"
        ),
    ]

    private static let gifts: [ReadingPassage] = [
        ReadingPassage(
            id: "p10s1", set: 10, session: 1,
            text: "من این گل را برای تو فرستادم.",
            spoken: "من این گلو واسه تو فرستادم.",
            meaning: "I sent you this flower.",
            meaningTR: "Bu çiçeği sana ben gönderdim.",
            latin: "man in gol rā barāye to ferestādam.",
            spokenLatin: "man in golo vāse to ferestādam.",
            prompt: "Who sent the flower, and who was it for?",
            promptTR: "Çiçeği kim göndermiş, kimin için göndermiş?"
        ),
        ReadingPassage(
            id: "p10s4", set: 10, session: 4,
            text: "این گل را برای خواهرت فرستادم.",
            spoken: "این گلو واسه خواهرت فرستادم.",
            meaning: "I sent this flower for your sister.",
            meaningTR: "Bu çiçeği kız kardeşin için gönderdim.",
            latin: "in gol rā barāye khāharat ferestādam.",
            spokenLatin: "in golo vāse khāharet ferestādam.",
            prompt: "Who should you pass the flower on to?",
            promptTR: "Çiçeği kime vermelisin?"
        ),
        ReadingPassage(
            id: "p10s2", set: 10, session: 2,
            text: "دلم برایت تنگ شده. ممنونم که گل فرستادی.",
            spoken: "دلم برات تنگ شده. مرسی که گل فرستادی.",
            meaning: "I miss you. Thank you for sending flowers.",
            meaningTR: "Seni özledim. Çiçek gönderdiğin için teşekkür ederim.",
            latin: "delam barāyat tang shode. mamnunam ke gol ferestādi.",
            spokenLatin: "delam barāt tang shode. mersi ke gol ferestādi.",
            prompt: "Which sentence would you use to thank someone for a gift?",
            promptTR: "Hediye için teşekkür etmek istesen hangi cümleyi kullanırsın?"
        ),
        ReadingPassage(
            id: "p10s5", set: 10, session: 5,
            text: "گل به دستم رسید. خیلی ممنونم.",
            spoken: "گل به دستم رسید. خیلی مرسی.",
            meaning: "I got the flower. Thank you so much.",
            meaningTR: "Çiçek elime ulaştı. Çok teşekkür ederim.",
            latin: "gol be dastam resid. kheyli mamnunam.",
            spokenLatin: "gol be dastam resid. kheyli mersi.",
            prompt: "Do you still need to ask whether the flower arrived?",
            promptTR: "Çiçeğin ulaşıp ulaşmadığını tekrar sormana gerek var mı?"
        ),
        ReadingPassage(
            id: "p10s3", set: 10, session: 3,
            text: "این کتاب را برای تو فرستادم. دلم برایت تنگ شده.",
            spoken: "این کتابو واسه تو فرستادم. دلم برات تنگ شده.",
            meaning: "I sent you this book. I miss you.",
            meaningTR: "Bu kitabı sana gönderdim. Seni özledim.",
            latin: "in ketāb rā barāye to ferestādam. delam barāyat tang shode.",
            spokenLatin: "in ketābo vāse to ferestādam. delam barāt tang shode.",
            prompt: "You find this note inside a book. Who misses whom?",
            promptTR: "Kitabın arasında bu notu buldun. Kim kimi özlemiş?"
        ),
        ReadingPassage(
            id: "p10s6", set: 10, session: 6,
            text: "عزیزم، خیلی ممنونم که امروز کنارم بودی.",
            spoken: "عزیزم، خیلی مرسی که امروز کنارم بودی.",
            meaning: "Darling, thank you so much for being there for me today.",
            meaningTR: "Canım, bugün yanımda olduğun için çok teşekkür ederim.",
            latin: "azizam, kheyli mamnunam ke emruz kenāram budi.",
            spokenLatin: "azizam, kheyli mersi ke emruz kenāram budi.",
            prompt: "What is the writer thanking you for?",
            promptTR: "Yazan kişi sana ne için teşekkür ediyor?"
        ),
        ReadingPassage(
            id: "p10s7", set: 10, session: 7,
            text: "دلم برای تو و مادرم تنگ شده.",
            spoken: "دلم واسه تو و مامانم تنگ شده.",
            meaning: "I miss you and my mother.",
            meaningTR: "Seni ve annemi özledim.",
            latin: "delam barāye to o mādaram tang shode.",
            spokenLatin: "delam vāse to o māmānam tang shode.",
            prompt: "If this message came to you, which two people would the writer be missing?",
            promptTR: "Bu mesaj sana geldiyse yazan kişi kimleri özlemiş?"
        ),
    ]

    private static let schedules: [ReadingPassage] = [
        ReadingPassage(
            id: "p11s1", set: 11, session: 1,
            text: "قبل از کار چای؟ بعد از کار اگر وقت داری، سینما؟",
            spoken: "قبل کار چایی؟ بعد کار اگه وقت داری، سینما؟",
            meaning: "Tea before work? A movie after work if you have time?",
            meaningTR: "İşten önce çay içelim mi? İşten sonra vaktin varsa sinemaya gidelim mi?",
            latin: "ghabl az kār chāy? ba'd az kār agar vaght dāri, sinemā?",
            spokenLatin: "ghabl-e kār chāyi? ba'd-e kār age vaght dāri, sinemā?",
            prompt: "Which activity could you fit in before your shift?",
            promptTR: "Mesaiye başlamadan önce hangisini yapabilirsin?"
        ),
        ReadingPassage(
            id: "p11s4", set: 11, session: 4,
            text: "قبل از کار نمی‌توانم. بعد از کار چای می‌خوری؟",
            spoken: "قبل کار نمی‌تونم. بعد کار چایی می‌خوری؟",
            meaning: "I can’t make it before work. Want to have tea after work?",
            meaningTR: "İşten önce gelemem. İş çıkışı çay içelim mi?",
            latin: "ghabl az kār nemitavānam. ba'd az kār chāy mikhori?",
            spokenLatin: "ghabl-e kār nemitunam. ba'd-e kār chāyi mikhori?",
            prompt: "When could you meet this person for tea?",
            promptTR: "Bu kişiyle çay içmek için ne zaman buluşabilirsin?"
        ),
        ReadingPassage(
            id: "p11s2", set: 11, session: 2,
            text: "من ساعت یک و دو وقت دارم. تو فقط ساعت دو می‌توانی.",
            spoken: "من ساعت یک و دو وقت دارم. تو فقط ساعت دو می‌تونی.",
            meaning: "I’m free at one and at two. You can only make it at two.",
            meaningTR: "Ben hem birde hem ikide müsaitim. Sen sadece ikide gelebilirsin.",
            latin: "man sā'at-e yek o do vaght dāram. to faghat sā'at-e do mitavāni.",
            spokenLatin: "man sā'at-e yek o do vaght dāram. to faghat sā'at-e do mituni.",
            prompt: "Which time works for both of you?",
            promptTR: "İkiniz için de uygun olan saat hangisi?"
        ),
        ReadingPassage(
            id: "p11s5", set: 11, session: 5,
            text: "از ظهر تا ساعت دو وقت دارم. چای می‌خواهی؟",
            spoken: "از ظهر تا ساعت دو وقت دارم. چایی می‌خوای؟",
            meaning: "I’m free from noon until two. Would you like some tea?",
            meaningTR: "Öğlen on ikiden ikiye kadar boşum. Çay ister misin?",
            latin: "az zohr tā sā'at-e do vaght dāram. chāy mikhāhi?",
            spokenLatin: "az zohr tā sā'at-e do vaght dāram. chāyi mikhāy?",
            prompt: "Your break starts at one. How long could you stay for tea?",
            promptTR: "Molan saat birde başlıyor. Çay için ne kadar vaktiniz olur?"
        ),
        ReadingPassage(
            id: "p11s3", set: 11, session: 3,
            text: "اگر ساعت دو وقت داری، با من به سینما می‌آیی؟",
            spoken: "اگه ساعت دو وقت داری، باهام میای سینما؟",
            meaning: "If you’re free at two, will you come to the movies with me?",
            meaningTR: "Saat ikide müsaitsen benimle sinemaya gelir misin?",
            latin: "agar sā'at-e do vaght dāri, bā man be sinemā miāyi?",
            spokenLatin: "age sā'at-e do vaght dāri, bāhām miyāy sinemā?",
            prompt: "What do you need to check in your calendar before saying yes?",
            promptTR: "Daveti kabul etmeden önce takviminde neyi kontrol etmelisin?"
        ),
        ReadingPassage(
            id: "p11s6", set: 11, session: 6,
            text: "اگر کارم زود تمام شود، با تو می‌آیم.",
            spoken: "اگه کارم زود تموم شه، باهات میام.",
            meaning: "If I finish work early, I’ll come with you.",
            meaningTR: "İşim erken biterse seninle gelirim.",
            latin: "agar kāram zud tamām shavad, bā to miāyam.",
            spokenLatin: "age kāram zud tamum she, bāhāt miyām.",
            prompt: "Can you count on having company yet?",
            promptTR: "Birlikte gideceğiniz kesin mi?"
        ),
        ReadingPassage(
            id: "p11s7", set: 11, session: 7,
            text: "من فقط قبل از کار وقت دارم. تو فقط بعد از کار.",
            spoken: "من فقط قبل کار وقت دارم. تو فقط بعد کار.",
            meaning: "I’m only free before work. You’re only free after work.",
            meaningTR: "Ben sadece işten önce müsaitim. Sen de sadece işten sonra.",
            latin: "man faghat ghabl az kār vaght dāram. to faghat ba'd az kār.",
            spokenLatin: "man faghat ghabl-e kār vaght dāram. to faghat ba'd-e kār.",
            prompt: "You work the same shift. Do your free times overlap?",
            promptTR: "Aynı vardiyada çalışıyorsunuz. Ortak boş vaktiniz var mı?"
        ),
    ]

    private static let evening: [ReadingPassage] = [
        ReadingPassage(
            id: "p12s1", set: 12, session: 1,
            text: "سینما یا باغ؟ قبول، ساعت هفت در باغ.",
            spoken: "سینما یا باغ؟ قبوله، ساعت هفت تو باغ.",
            meaning: "The cinema or the garden? Agreed, seven in the garden.",
            meaningTR: "Sinema mı, bahçe mi? Tamam, saat yedide bahçede.",
            latin: "sinemā yā bāgh? ghabul, sā'at-e haft dar bāgh.",
            spokenLatin: "sinemā yā bāgh? ghabule, sā'at-e haft tu bāgh.",
            prompt: "Which meeting place did they settle on?",
            promptTR: "Buluşmak için hangi yerde anlaştılar?"
        ),
        ReadingPassage(
            id: "p12s4", set: 12, session: 4,
            text: "برای شام خانه یا باغ؟ هنوز نمی‌دانم.",
            spoken: "واسه شام خونه یا باغ؟ هنوز نمی‌دونم.",
            meaning: "Dinner at home or in the garden? I don’t know yet.",
            meaningTR: "Akşam yemeği evde mi, bahçede mi? Henüz bilmiyorum.",
            latin: "barāye shām khāne yā bāgh? hanuz nemidānam.",
            spokenLatin: "vāse shām khune yā bāgh? hanuz nemidunam.",
            prompt: "Can you send everyone a definite meeting place yet?",
            promptTR: "Buluşma yerini gruba kesin olarak bildirebilir misin?"
        ),
        ReadingPassage(
            id: "p12s2", set: 12, session: 2,
            text: "تو ساعت هفت می‌آیی. من دیرتر، ساعت هشت می‌رسم.",
            spoken: "تو ساعت هفت میای. من دیرتر، ساعت هشت می‌رسم.",
            meaning: "You’re coming at seven. I’ll arrive later, at eight.",
            meaningTR: "Sen yedide geliyorsun. Ben daha geç, sekizde varacağım.",
            latin: "to sā'at-e haft miāyi. man dirtar, sā'at-e hasht miresam.",
            spokenLatin: "to sā'at-e haft miyāy. man dirtar, sā'at-e hasht miresam.",
            prompt: "Which of you will arrive last?",
            promptTR: "İkinizden hangisi daha geç varacak?"
        ),
        ReadingPassage(
            id: "p12s5", set: 12, session: 5,
            text: "اگر دیر رسیدم، کنار سینما منتظر من بمان.",
            spoken: "اگه دیر رسیدم، کنار سینما منتظرم بمون.",
            meaning: "If I’m late, wait for me next to the cinema.",
            meaningTR: "Geç kalırsam beni sinemanın yanında bekle.",
            latin: "agar dir residam, kenār-e sinemā montazer-e man bemān.",
            spokenLatin: "age dir residam, kenār-e sinemā montazeram bemun.",
            prompt: "Where should you wait if the other person is late?",
            promptTR: "Diğer kişi gecikirse onu nerede beklemelisin?"
        ),
        ReadingPassage(
            id: "p12s3", set: 12, session: 3,
            text: "ساعت هفت در باغ؟ نه، ساعت هشت در سینما. قبول.",
            spoken: "ساعت هفت تو باغ؟ نه، ساعت هشت تو سینما. قبوله.",
            meaning: "Seven in the garden? No, eight at the cinema. Agreed.",
            meaningTR: "Yedide bahçede mi? Hayır, sekizde sinemada. Anlaştık.",
            latin: "sā'at-e haft dar bāgh? na, sā'at-e hasht dar sinemā. ghabul.",
            spokenLatin: "sā'at-e haft tu bāgh? na, sā'at-e hasht tu sinemā. ghabule.",
            prompt: "What time and place should go in your calendar?",
            promptTR: "Takvimine hangi saati ve yeri yazmalısın?"
        ),
        ReadingPassage(
            id: "p12s6", set: 12, session: 6,
            text: "قرار ما ساعت هفت بود. نیم ساعت دیرتر بیا.",
            spoken: "قرارمون ساعت هفت بود. نیم ساعت دیرتر بیا.",
            meaning: "We were going to meet at seven. Come half an hour later.",
            meaningTR: "Yedide buluşacaktık. Yarım saat daha geç gel.",
            latin: "gharār-e mā sā'at-e haft bud. nim sā'at dirtar biyā.",
            spokenLatin: "gharāremun sā'at-e haft bud. nim sā'at dirtar biyā.",
            prompt: "What time should you arrive now?",
            promptTR: "Yeni plana göre saat kaçta varmalısın?"
        ),
        ReadingPassage(
            id: "p12s7", set: 12, session: 7,
            text: "اگر وقت داری، ساعت هشت در خانه؟ قبول، می‌آیم.",
            spoken: "اگه وقت داری، ساعت هشت خونه؟ قبوله، میام.",
            meaning: "If you’re free, shall we meet at home at eight? Yes, I’ll come.",
            meaningTR: "Müsaitsen sekizde evde buluşalım mı? Tamam, geliyorum.",
            latin: "agar vaght dāri, sā'at-e hasht dar khāne? ghabul, miāyam.",
            spokenLatin: "age vaght dāri, sā'at-e hasht khune? ghabule, miyām.",
            prompt: "Can you mark this meeting as confirmed? Where and when?",
            promptTR: "Buluşma kesinleşti mi? Nerede, saat kaçta?"
        ),
    ]

    private static let market: [ReadingPassage] = [
        ReadingPassage(
            id: "p13s1", set: 13, session: 1,
            text: "سیب، ۲ عدد.",
            spoken: "دو تا سیب.",
            meaning: "2 apples.",
            meaningTR: "Elma, 2 adet.",
            latin: "sib, do adad.",
            spokenLatin: "do tā sib.",
            prompt: "How many apples should you put in the bag?",
            promptTR: "Poşete kaç elma koymalısın?"
        ),
        ReadingPassage(
            id: "p13s4", set: 13, session: 4,
            text: "مامان جان، ۲ عدد سیب کافی است؟",
            spoken: "مامان جون، دو تا سیب کافیه؟",
            meaning: "Mom, are 2 apples enough?",
            meaningTR: "Anneciğim, 2 elma yeter mi?",
            latin: "māmān jān, do adad sib kāfi ast?",
            spokenLatin: "māmān jun, do tā sib kāfiye?",
            prompt: "How many apples is the shopper thinking of buying?",
            promptTR: "Alışveriş yapan kişi kaç elma almayı düşünüyor?"
        ),
        ReadingPassage(
            id: "p13s2", set: 13, session: 2,
            text: "۱ کیلو سیب، نه ۱ عدد.",
            spoken: "یه کیلو سیب، نه یه دونه.",
            meaning: "1 kilo of apples, not 1 apple.",
            meaningTR: "1 kilo elma, 1 tane değil.",
            latin: "yek kilo sib, na yek adad.",
            spokenLatin: "ye kilo sib, na ye dune.",
            prompt: "Should the seller weigh the apples or hand over a single apple?",
            promptTR: "Satıcı elmaları tartmalı mı, tek bir elma mı vermeli?"
        ),
        ReadingPassage(
            id: "p13s5", set: 13, session: 5,
            text: "سیب را کیلویی می‌فروشید یا دانه‌ای؟",
            spoken: "سیبو کیلویی می‌فروشین یا دونه‌ای؟",
            meaning: "Do you sell apples by the kilo or by the piece?",
            meaningTR: "Elmayı kiloyla mı satıyorsunuz, taneyle mi?",
            latin: "sib rā kiluyi miforushid yā dāne-i?",
            spokenLatin: "sibo kiluyi miforushin yā dune-i?",
            prompt: "What two ways of selling apples is the shopper asking about?",
            promptTR: "Müşteri elmanın hangi iki şekilde satılabileceğini soruyor?"
        ),
        ReadingPassage(
            id: "p13s3", set: 13, session: 3,
            text: "۱ کیلو بادام و ۲ عدد سیب می‌خواهم.",
            spoken: "یه کیلو بادوم و دو تا سیب می‌خوام.",
            meaning: "I’d like 1 kilo of almonds and 2 apples.",
            meaningTR: "1 kilo badem ve 2 elma istiyorum.",
            latin: "yek kilo bādām o do adad sib mikhāham.",
            spokenLatin: "ye kilo bādum o do tā sib mikhām.",
            prompt: "How much should the almonds weigh on the scale?",
            promptTR: "Bademleri tartarken terazide kaç kilo görmelisin?"
        ),
        ReadingPassage(
            id: "p13s6", set: 13, session: 6,
            text: "برای کیک ۱ عدد سیب کم داریم.",
            spoken: "واسه کیک یه دونه سیب کم داریم.",
            meaning: "We’re one apple short for the cake.",
            meaningTR: "Kek için 1 elmamız eksik.",
            latin: "barāye keyk yek adad sib kam dārim.",
            spokenLatin: "vāse keyk ye dune sib kam dārim.",
            prompt: "How many more apples do you need to buy?",
            promptTR: "Kaç elma daha almalısın?"
        ),
        ReadingPassage(
            id: "p13s7", set: 13, session: 7,
            text: "۱ عدد سیب برای من و ۲ کیلو برای خانه.",
            spoken: "یه دونه سیب واسه من و دو کیلو واسه خونه.",
            meaning: "1 apple for me and 2 kilos for home.",
            meaningTR: "Bana 1 elma, eve de 2 kilo elma.",
            latin: "yek adad sib barāye man o do kilo barāye khāne.",
            spokenLatin: "ye dune sib vāse man o do kilo vāse khune.",
            prompt: "How many kilos should go in the bag for home?",
            promptTR: "Eve gidecek poşete kaç kilo elma koymalısın?"
        ),
    ]

    private static let bakery: [ReadingPassage] = [
        ReadingPassage(
            id: "p14s1", set: 14, session: 1,
            text: "نان سنگک می‌خواهم، نه نان بربری.",
            spoken: "نون سنگک می‌خوام، نه نون بربری.",
            meaning: "I’d like sangak bread, not barbari.",
            meaningTR: "Sangak ekmeği istiyorum, barbari değil.",
            latin: "nān-e sangak mikhāham, na nān-e barbari.",
            spokenLatin: "nun-e sangak mikhām, na nun-e barbari.",
            prompt: "Which bread should you ask the baker for?",
            promptTR: "Fırıncıdan hangi ekmeği istemelisin?"
        ),
        ReadingPassage(
            id: "p14s4", set: 14, session: 4,
            text: "برای صبحانه نان سنگک تازه می‌خواهی؟",
            spoken: "واسه صبحونه نون سنگک تازه می‌خوای؟",
            meaning: "Would you like fresh sangak for breakfast?",
            meaningTR: "Kahvaltıya taze sangak ekmeği ister misin?",
            latin: "barāye sobhāne nān-e sangak-e tāze mikhāhi?",
            spokenLatin: "vāse sobhune nun-e sangak-e tāze mikhāy?",
            prompt: "Which meal should the bread be ready for?",
            promptTR: "Ekmek hangi öğüne yetişmeli?"
        ),
        ReadingPassage(
            id: "p14s2", set: 14, session: 2,
            text: "نان سنگک تمام شده است. فقط بربری داریم.",
            spoken: "نون سنگک تموم شده. فقط بربری داریم.",
            meaning: "We’ve sold out of sangak. We only have barbari.",
            meaningTR: "Sangak ekmeği bitti. Elimizde sadece barbari var.",
            latin: "nān-e sangak tamām shode ast. faghat barbari dārim.",
            spokenLatin: "nun-e sangak tamum shode. faghat barbari dārim.",
            prompt: "Which bread is sold out at this bakery?",
            promptTR: "Bu fırında hangi ekmek tükenmiş?"
        ),
        ReadingPassage(
            id: "p14s5", set: 14, session: 5,
            text: "نان بربری تا ساعت دو آماده نمی‌شود.",
            spoken: "نون بربری تا ساعت دو آماده نمی‌شه.",
            meaning: "The barbari won’t be ready until two.",
            meaningTR: "Barbari ekmeği saat ikiden önce hazır olmayacak.",
            latin: "nān-e barbari tā sā'at-e do āmāde nemishavad.",
            spokenLatin: "nun-e barbari tā sā'at-e do āmāde nemishe.",
            prompt: "You’ll be there at one. Can you pick up the bread then?",
            promptTR: "Saat birde fırında olacaksın. O saatte ekmeği alabilir misin?"
        ),
        ReadingPassage(
            id: "p14s3", set: 14, session: 3,
            text: "به‌جای نان سنگک، ۲ عدد نان بربری می‌خواهم.",
            spoken: "به‌جای نون سنگک، دو تا نون بربری می‌خوام.",
            meaning: "I’d like 2 loaves of barbari instead of sangak.",
            meaningTR: "Sangak yerine 2 tane barbari ekmeği istiyorum.",
            latin: "be jāye nān-e sangak, do adad nān-e barbari mikhāham.",
            spokenLatin: "be jāye nun-e sangak, do tā nun-e barbari mikhām.",
            prompt: "What goes in the bag after the change, and how many?",
            promptTR: "Değişiklikten sonra poşete hangi ekmekten kaç tane koymalısın?"
        ),
        ReadingPassage(
            id: "p14s6", set: 14, session: 6,
            text: "برای نان بربری در کدام صف بایستم؟ صف سمت چپ.",
            spoken: "واسه نون بربری تو کدوم صف وایسم؟ صف سمت چپ.",
            meaning: "Which line should I join for barbari? The one on the left.",
            meaningTR: "Barbari ekmeği için hangi sıraya gireyim? Soldaki sıraya.",
            latin: "barāye nān-e barbari dar kodām saf bāyestam? saf-e samt-e chap.",
            spokenLatin: "vāse nun-e barbari tu kodum saf vāysam? saf-e samt-e chap.",
            prompt: "Facing the counter, which line should you join?",
            promptTR: "Tezgâha bakarken hangi taraftaki sıraya girmelisin?"
        ),
        ReadingPassage(
            id: "p14s7", set: 14, session: 7,
            text: "نان بربری تمام شده است. نان سنگک می‌خواهی؟",
            spoken: "نون بربری تموم شده. نون سنگک می‌خوای؟",
            meaning: "The barbari is sold out. Would you like sangak?",
            meaningTR: "Barbari ekmeği bitti. Sangak ister misin?",
            latin: "nān-e barbari tamām shode ast. nān-e sangak mikhāhi?",
            spokenLatin: "nun-e barbari tamum shode. nun-e sangak mikhāy?",
            prompt: "Which bread is being offered as a substitute?",
            promptTR: "Kalmayan ekmeğin yerine hangi ekmek öneriliyor?"
        ),
    ]

    private static let menu: [ReadingPassage] = [
        ReadingPassage(
            id: "p15s1", set: 15, session: 1,
            text: "غذای ظهر: مرغ. نوشیدنی: آب یا چای.",
            spoken: "واسه ظهر مرغ داریم. نوشیدنی هم آب یا چایی.",
            meaning: "Chicken for lunch. Water or tea to drink.",
            meaningTR: "Öğle yemeğinde tavuk var. İçecek olarak su veya çay.",
            latin: "ghazāye zohr, morgh. nushidani, āb yā chāy.",
            spokenLatin: "vāse zohr morgh dārim. nushidani ham āb yā chāyi.",
            prompt: "Which two choices are listed under drinks?",
            promptTR: "İçecek başlığının altında hangi iki seçenek var?"
        ),
        ReadingPassage(
            id: "p15s4", set: 15, session: 4,
            text: "نوشیدنی گرم: چای. نوشیدنی سرد: شیر.",
            spoken: "چایی گرمه، شیر سرده.",
            meaning: "The hot drink is tea. The cold drink is milk.",
            meaningTR: "Sıcak içecek çay, soğuk içecek süt.",
            latin: "nushidani-ye garm, chāy. nushidani-ye sard, shir.",
            spokenLatin: "chāyi garme, shir sarde.",
            prompt: "Which drink would you order if you wanted something cold?",
            promptTR: "Soğuk bir şey içmek istersen hangisini söylersin?"
        ),
        ReadingPassage(
            id: "p15s2", set: 15, session: 2,
            text: "صبحانه با چای است. شیر را جدا سفارش دهید.",
            spoken: "صبحونه با چاییه. شیرو جدا سفارش بدین.",
            meaning: "Breakfast comes with tea. Please order milk separately.",
            meaningTR: "Kahvaltıya çay dahil. Sütü ayrıca sipariş edin.",
            latin: "sobhāne bā chāy ast. shir rā jodā sefāresh dahid.",
            spokenLatin: "sobhune bā chāyiye. shiro jodā sefāresh bedin.",
            prompt: "Which drink comes with breakfast, and which must you ask for?",
            promptTR: "Kahvaltıya hangi içecek dahil, hangisini ayrıca istemelisin?"
        ),
        ReadingPassage(
            id: "p15s5", set: 15, session: 5,
            text: "صبحانه برای دو نفر با دو چای و یک نان.",
            spoken: "صبحونه واسه دو نفر با دو تا چایی و یه نون.",
            meaning: "Breakfast for two with two teas and one loaf of bread.",
            meaningTR: "İki kişilik kahvaltıda iki çay ve bir ekmek var.",
            latin: "sobhāne barāye do nafar bā do chāy o yek nān.",
            spokenLatin: "sobhune vāse do nafar bā do tā chāyi o ye nun.",
            prompt: "Can each person have a tea without ordering another one?",
            promptTR: "Bir çay daha söylemeden ikiniz de çay içebilir misiniz?"
        ),
        ReadingPassage(
            id: "p15s3", set: 15, session: 3,
            text: "غذای ظهر با آب است. چای را جدا سفارش دهید.",
            spoken: "غذای ظهر با آبه. چایی رو جدا سفارش بدین.",
            meaning: "Lunch comes with water. Please order tea separately.",
            meaningTR: "Öğle yemeğinin yanında su geliyor. Çayı ayrıca sipariş edin.",
            latin: "ghazāye zohr bā āb ast. chāy rā jodā sefāresh dahid.",
            spokenLatin: "ghazāye zohr bā ābe. chāyi ro jodā sefāresh bedin.",
            prompt: "If you order only lunch, which drink will arrive?",
            promptTR: "Sadece öğle yemeği söylersen yanında hangi içecek gelir?"
        ),
        ReadingPassage(
            id: "p15s6", set: 15, session: 6,
            text: "اگر چای نمی‌خواهی، به‌جای آن شیر می‌آورم.",
            spoken: "اگه چایی نمی‌خوای، به جاش شیر میارم.",
            meaning: "If you don’t want tea, I’ll bring milk instead.",
            meaningTR: "Çay istemiyorsan onun yerine süt getiririm.",
            latin: "agar chāy nemikhāhi, be jāye ān shir miāvaram.",
            spokenLatin: "age chāyi nemikhāy, be jāsh shir miyāram.",
            prompt: "What can you have instead of tea?",
            promptTR: "Çay yerine hangi içeceği alabilirsin?"
        ),
        ReadingPassage(
            id: "p15s7", set: 15, session: 7,
            text: "صبحانه: نان و پنیر با شیر. چای را جدا سفارش دهید.",
            spoken: "صبحونه نون و پنیر با شیره. چایی رو جدا سفارش بدین.",
            meaning: "Breakfast is bread and cheese with milk. Please order tea separately.",
            meaningTR: "Kahvaltıda ekmek, peynir ve süt var. Çayı ayrıca sipariş edin.",
            latin: "sobhāne, nān o panir bā shir. chāy rā jodā sefāresh dahid.",
            spokenLatin: "sobhune nun o panir bā shire. chāyi ro jodā sefāresh bedin.",
            prompt: "Which drink is included with the bread and cheese?",
            promptTR: "Ekmekle peynirin yanında hangi içecek geliyor?"
        ),
    ]

    private static let delivery: [ReadingPassage] = [
        ReadingPassage(
            id: "p16s1", set: 16, session: 1,
            text: "من ۲ سیب، ۱ نان و ۲ بطری آب سفارش دادم.",
            spoken: "من دو تا سیب، یه نون و دو بطری آب سفارش دادم.",
            meaning: "I ordered two apples, one loaf of bread and two bottles of water.",
            meaningTR: "İki elma, bir ekmek ve iki şişe su sipariş ettim.",
            latin: "man do sib, yek nān o do botri āb sefāresh dādam.",
            spokenLatin: "man do tā sib, ye nun o do botri āb sefāresh dādam.",
            prompt: "How many apples, loaves and bottles should you pack?",
            promptTR: "Pakete kaç elma, kaç ekmek ve kaç şişe su koymalısın?"
        ),
        ReadingPassage(
            id: "p16s4", set: 16, session: 4,
            text: "در بسته فقط ۱ بطری شیر بود. ۲ بطری سفارش دادم.",
            spoken: "تو بسته فقط یه بطری شیر بود. دو بطری سفارش دادم.",
            meaning: "There was only one bottle of milk in the bag. I ordered two.",
            meaningTR: "Pakette sadece bir şişe süt vardı. İki şişe sipariş etmiştim.",
            latin: "dar baste faghat yek botri shir bud. do botri sefāresh dādam.",
            spokenLatin: "tu baste faghat ye botri shir bud. do botri sefāresh dādam.",
            prompt: "How many bottles are still missing?",
            promptTR: "Kaç şişe eksik kalmış?"
        ),
        ReadingPassage(
            id: "p16s2", set: 16, session: 2,
            text: "سفارش: ۲ سیب و ۱ نان. تحویل: ۲ سیب و ۲ نان.",
            spoken: "دو تا سیب و یه نون خواستم. دو تا سیب و دو تا نون رسید.",
            meaning: "Ordered two apples and one loaf. Received two apples and two loaves.",
            meaningTR: "Siparişte iki elma ve bir ekmek vardı. İki elma ve iki ekmek geldi.",
            latin: "sefāresh, do sib o yek nān. tahvil, do sib o do nān.",
            spokenLatin: "do tā sib o ye nun khāstam. do tā sib o do tā nun resid.",
            prompt: "Which item arrived in a different quantity?",
            promptTR: "Hangi ürün sipariştekinden farklı sayıda geldi?"
        ),
        ReadingPassage(
            id: "p16s5", set: 16, session: 5,
            text: "سفارش: ۱ کیلو سیب. تحویل: ۱ عدد سیب.",
            spoken: "یه کیلو سیب خواستم. یه دونه سیب رسید.",
            meaning: "Ordered one kilo of apples. Received a single apple.",
            meaningTR: "Bir kilo elma sipariş edildi. Bir tane elma geldi.",
            latin: "sefāresh, yek kilo sib. tahvil, yek adad sib.",
            spokenLatin: "ye kilo sib khāstam. ye dune sib resid.",
            prompt: "Both numbers are one. What went wrong with the delivery?",
            promptTR: "İki listede de bir yazıyor. Teslimatta ne yanlış gitmiş?"
        ),
        ReadingPassage(
            id: "p16s3", set: 16, session: 3,
            text: "سفارش: ۲ نان و ۱ سیب. تحویل: ۲ نان.",
            spoken: "دو تا نون و یه سیب خواستم. دو تا نون رسید.",
            meaning: "Ordered two loaves and one apple. Received two loaves.",
            meaningTR: "İki ekmek ve bir elma sipariş edildi. İki ekmek geldi.",
            latin: "sefāresh, do nān o yek sib. tahvil, do nān.",
            spokenLatin: "do tā nun o ye sib khāstam. do tā nun resid.",
            prompt: "Which item should you report as missing?",
            promptTR: "Hangi ürünün eksik olduğunu bildirmelisin?"
        ),
        ReadingPassage(
            id: "p16s6", set: 16, session: 6,
            text: "نان بربری تمام شده. بسته را بدون نان بفرستیم؟",
            spoken: "نون بربری تموم شده. بسته رو بدون نون بفرستیم؟",
            meaning: "We’re out of barbari bread. Shall we send the package without bread?",
            meaningTR: "Barbari ekmeği bitti. Paketi ekmeksiz gönderelim mi?",
            latin: "nān-e barbari tamām shode. baste rā bedun-e nān beferestim?",
            spokenLatin: "nun-e barbari tamum shode. baste ro bedun-e nun beferestim?",
            prompt: "If you agree, what will be left out of the package?",
            promptTR: "Kabul edersen pakette ne olmayacak?"
        ),
        ReadingPassage(
            id: "p16s7", set: 16, session: 7,
            text: "سفارش: ۱ سیب و ۲ بطری آب. تحویل: ۱ سیب و ۱ بطری آب.",
            spoken: "یه سیب و دو بطری آب خواستم. یه سیب و یه بطری آب رسید.",
            meaning: "Ordered one apple and two bottles of water. Received one apple and one bottle.",
            meaningTR: "Bir elma ve iki şişe su sipariş edildi. Bir elma ve bir şişe su geldi.",
            latin: "sefāresh, yek sib o do botri āb. tahvil, yek sib o yek botri āb.",
            spokenLatin: "ye sib o do botri āb khāstam. ye sib o ye botri āb resid.",
            prompt: "What should the seller still send, and how much?",
            promptTR: "Satıcının hâlâ hangi üründen ne kadar göndermesi gerekiyor?"
        ),
    ]
}
