/// A possible answer to a familiar message. Keep the original wording attached
/// so that an edited passage never receives an obsolete sample by ID alone.
public struct ReadingReply: Equatable, Sendable {
    public let source: String
    public let prompt: String
    public let promptTR: String
    public let text: String
    public let latin: String
    public let meaning: String
    public let meaningTR: String

    public static func forPassage(_ reading: ReadingPassage) -> ReadingReply? {
        guard reading.session == 3 || reading.session == 7,
              let example = byID[reading.id], example.source == reading.text else { return nil }
        return example
    }

    private static let byID: [String: ReadingReply] = [
        "p01s3": ReadingReply(
            source: "نان و پنیر می‌خواهی؟ فقط نان، ممنون.",
            prompt: "You only want cheese. What would you say instead?",
            promptTR: "Sen sadece peynir istiyorsun. Nasıl cevap verirsin?",
            text: "فقط پنیر، ممنون.",
            latin: "faghat panir, mamnun.",
            meaning: "Just cheese, thanks.",
            meaningTR: "Sadece peynir, teşekkürler."
        ),
        "p01s7": ReadingReply(
            source: "آب و شیر می‌خواهی؟ فقط شیر، ممنون.",
            prompt: "You’d prefer tea. How would you decline both drinks and ask for tea?",
            promptTR: "İkisini de istemiyorsun. Nasıl teşekkür edip çay istersin?",
            text: "نه، ممنون. چای می‌خواهم.",
            latin: "na, mamnun. chāy mikhāham.",
            meaning: "No, thanks. I’d like tea.",
            meaningTR: "Hayır, teşekkürler. Çay istiyorum."
        ),
        "p02s3": ReadingReply(
            source: "جمعه ساعت یک برای چای به خانه می‌آیی؟",
            prompt: "You can go. How would you confirm the day and time?",
            promptTR: "Gidebilirsin. Günü ve saati söyleyerek daveti nasıl kabul edersin?",
            text: "جمعه ساعت یک می‌آیم.",
            latin: "jom'e sā'at-e yek miāyam.",
            meaning: "I’ll come on Friday at one.",
            meaningTR: "Cuma günü saat birde geleceğim."
        ),
        "p02s7": ReadingReply(
            source: "جمعه ساعت یک با بابا به بازار می‌آیم.",
            prompt: "You’re going there with Mom. What would you tell the group?",
            promptTR: "Sen de aynı yere annenle gideceksin. Gruba ne yazarsın?",
            text: "من با مامان به بازار می‌آیم.",
            latin: "man bā māmān be bāzār miāyam.",
            meaning: "I’ll come to the market with Mom.",
            meaningTR: "Ben pazara annemle geleceğim."
        ),
        "p03s3": ReadingReply(
            source: "من به بازار رسیدم. بابا هنوز در راه است.",
            prompt: "You’ve just got home. What update would you send?",
            promptTR: "Sen de az önce eve vardın. Nasıl haber verirsin?",
            text: "من همین حالا به خانه رسیدم.",
            latin: "man hamin hālā be khāne residam.",
            meaning: "I just got home.",
            meaningTR: "Ben az önce eve vardım."
        ),
        "p03s7": ReadingReply(
            source: "با بابا به خانه رسیدم. خاله هنوز در راه است.",
            prompt: "Ask the person still on the way if she’s coming home. How would you address her?",
            promptTR: "Yoldaki kişiye eve gelip gelmeyeceğini nasıl sorarsın?",
            text: "خاله جان، به خانه می‌آیی؟",
            latin: "khāle jān, be khāne miāyi?",
            meaning: "Auntie, are you coming home?",
            meaningTR: "Teyzeciğim, eve geliyor musun?"
        ),
        "p04s3": ReadingReply(
            source: "به‌جای امروز، فردا ساعت یک برای چای می‌آیی؟",
            prompt: "Tomorrow won’t work. How would you suggest Friday instead?",
            promptTR: "Yarın gelemiyorsun. Cuma gününü nasıl önerirsin?",
            text: "فردا نمی‌توانم بیایم. جمعه چطور است؟",
            latin: "fardā nemitavānam biyāyam. jom'e chetor ast?",
            meaning: "I can’t come tomorrow. How about Friday?",
            meaningTR: "Yarın gelemem. Cuma nasıl olur?"
        ),
        "p04s7": ReadingReply(
            source: "فردا به‌جای ساعت دو، ساعت یک به بازار می‌آیم.",
            prompt: "The new time won’t work. How would you suggest the original time?",
            promptTR: "Yeni saat sana uymuyor. Eski saati nasıl önerirsin?",
            text: "ساعت یک نمی‌توانم بیایم. ساعت دو چطور است؟",
            latin: "sā'at-e yek nemitavānam biyāyam. sā'at-e do chetor ast?",
            meaning: "I can’t come at one. How about two?",
            meaningTR: "Saat birde gelemem. İki nasıl olur?"
        ),
        "p05s3": ReadingReply(
            source: "جمعه برای چای به خانه عمه می‌آیی؟",
            prompt: "The invitation has no time. How would you ask for it?",
            promptTR: "Davette eksik kalan saat bilgisini nasıl sorarsın?",
            text: "جمعه ساعت چند؟",
            latin: "jom'e sā'at-e chand?",
            meaning: "What time on Friday?",
            meaningTR: "Cuma günü saat kaçta?"
        ),
        "p05s7": ReadingReply(
            source: "عمه هنوز در راه است. خاله در باغ منتظر ماست.",
            prompt: "You’re with the aunt who’s waiting. How would you say where you are and who’s with you?",
            promptTR: "Sen bekleyen akrabanın yanındasın. Nerede, kiminle olduğunu nasıl söylersin?",
            text: "من با خاله در باغ هستم.",
            latin: "man bā khāle dar bāgh hastam.",
            meaning: "I’m in the garden with Mom’s sister.",
            meaningTR: "Bahçede teyzemle birlikteyim."
        ),
        "p06s3": ReadingReply(
            source: "این عکس دختر و پسر خواهرم است.",
            prompt: "Now send your own photo. How would you say it shows you and your sister?",
            promptTR: "Şimdi kendi fotoğrafını gönderiyorsun. Kız kardeşinle birlikte olduğunu nasıl söylersin?",
            text: "این عکس من و خواهرم است.",
            latin: "in aks-e man o khāharam ast.",
            meaning: "This is a photo of me and my sister.",
            meaningTR: "Bu, benimle kız kardeşimin fotoğrafı."
        ),
        "p06s7": ReadingReply(
            source: "این عکس پسر عمه با خواهرش است.",
            prompt: "You’re next to Mom in another picture. What caption would you write?",
            promptTR: "Başka bir fotoğrafta annenin yanındasın. Altına ne yazarsın?",
            text: "در این عکس، من کنار مامان هستم.",
            latin: "dar in aks, man kenār-e māmān hastam.",
            meaning: "In this photo I’m next to Mom.",
            meaningTR: "Bu fotoğrafta annemin yanındayım."
        ),
        "p07s3": ReadingReply(
            source: "من نان و پنیر می‌آورم. چه کسی آب می‌آورد؟",
            prompt: "You’ll bring the missing item. How would you volunteer?",
            promptTR: "Eksik kalan malzemeyi sen getireceksin. Nasıl gönüllü olursun?",
            text: "من آب می‌آورم.",
            latin: "man āb miāvaram.",
            meaning: "I’ll bring water.",
            meaningTR: "Suyu ben getireceğim."
        ),
        "p07s7": ReadingReply(
            source: "به‌جای بابا، عمه نان می‌آورد. من پنیر می‌آورم.",
            prompt: "Bread and cheese are covered. How would you offer to bring apples?",
            promptTR: "Ekmek ve peynir tamam. Sen de elma getireceğini nasıl söylersin?",
            text: "من هم سیب می‌آورم.",
            latin: "man ham sib miāvaram.",
            meaning: "I’ll bring apples too.",
            meaningTR: "Ben de elma getireceğim."
        ),
        "p08s3": ReadingReply(
            source: "عمه نمی‌تواند بیاید. به‌جای عمه، عمو سیب می‌آورد.",
            prompt: "How would you ask the person bringing the apples when they’ll get to the garden?",
            promptTR: "Elmaları getirecek kişiye bahçeye kaçta geleceğini nasıl sorarsın?",
            text: "عمو جان، ساعت چند به باغ می‌آیی؟",
            latin: "amu jān, sā'at-e chand be bāgh miāyi?",
            meaning: "Uncle, what time are you coming to the garden?",
            meaningTR: "Amcacığım, bahçeye saat kaçta geleceksin?"
        ),
        "p08s7": ReadingReply(
            source: "به‌جای خاله، خواهرم چای می‌آورد. خاله آب می‌آورد.",
            prompt: "They’ve sorted out drinks. How would you offer to bring bread and cheese?",
            promptTR: "İçecekler tamam. Ekmekle peyniri sen getireceksen ne yazarsın?",
            text: "من نان و پنیر می‌آورم.",
            latin: "man nān o panir miāvaram.",
            meaning: "I’ll bring bread and cheese.",
            meaningTR: "Ekmekle peyniri ben getireceğim."
        ),
        "p09s3": ReadingReply(
            source: "استاد، شما فردا هم به باغ می‌آیید؟",
            prompt: "Invite the same teacher for tea tomorrow. How would you ask politely?",
            promptTR: "Aynı hocayı yarın çaya davet etsen nasıl kibarca sorarsın?",
            text: "استاد، شما فردا برای چای می‌آیید؟",
            latin: "ostād, shomā fardā barāye chāy miāyid?",
            meaning: "Professor, would you come for tea tomorrow?",
            meaningTR: "Hocam, yarın çaya gelir misiniz?"
        ),
        "p09s7": ReadingReply(
            source: "سلام، تو با من می‌آیی؟ استاد هم می‌آید.",
            prompt: "You’ll go with your friend. How would you answer informally?",
            promptTR: "Arkadaşınla gideceksin. “Sen” diye hitap ederek nasıl cevap verirsin?",
            text: "با تو می‌آیم.",
            latin: "bā to miāyam.",
            meaning: "I’ll come with you.",
            meaningTR: "Seninle geleceğim."
        ),
        "p10s3": ReadingReply(
            source: "این کتاب را برای تو فرستادم. دلم برایت تنگ شده.",
            prompt: "You feel the same way. What would you write back?",
            promptTR: "Sen de aynı duyguyu paylaşıyorsun. Ne yazarsın?",
            text: "من هم دلم برایت تنگ شده.",
            latin: "man ham delam barāyat tang shode.",
            meaning: "I miss you too.",
            meaningTR: "Ben de seni özledim."
        ),
        "p10s7": ReadingReply(
            source: "دلم برای تو و مادرم تنگ شده.",
            prompt: "You sent the writer a flower. How would you say it came from you?",
            promptTR: "Mesajı yazan kişiye bir çiçek yolladın. Gönderenin sen olduğunu nasıl söylersin?",
            text: "این گل را من برای تو فرستادم.",
            latin: "in gol rā man barāye to ferestādam.",
            meaning: "I’m the one who sent you this flower.",
            meaningTR: "Bu çiçeği sana ben gönderdim."
        ),
        "p11s3": ReadingReply(
            source: "اگر ساعت دو وقت داری، با من به سینما می‌آیی؟",
            prompt: "You’re free. How would you confirm the proposed time and accept?",
            promptTR: "Müsaitsin. Önerilen saati de söyleyerek daveti nasıl kabul edersin?",
            text: "ساعت دو وقت دارم. با تو می‌آیم.",
            latin: "sā'at-e do vaght dāram. bā to miāyam.",
            meaning: "I’m free at two. I’ll come with you.",
            meaningTR: "İkide müsaitim. Seninle gelirim."
        ),
        "p11s7": ReadingReply(
            source: "من فقط قبل از کار وقت دارم. تو فقط بعد از کار.",
            prompt: "You both have Friday off. How would you suggest meeting at two that day?",
            promptTR: "Cuma günü ikiniz de izinlisiniz. O gün ikide buluşmayı nasıl önerirsin?",
            text: "جمعه ساعت دو چطور است؟",
            latin: "jom'e sā'at-e do chetor ast?",
            meaning: "How about Friday at two?",
            meaningTR: "Cuma saat iki nasıl olur?"
        ),
        "p12s3": ReadingReply(
            source: "ساعت هفت در باغ؟ نه، ساعت هشت در سینما. قبول.",
            prompt: "Confirm the final plan in one line. When and where will you come?",
            promptTR: "Son planı tek cümleyle onayla. Nereye, kaçta geleceksin?",
            text: "قبول، ساعت هشت به سینما می‌آیم.",
            latin: "ghabul, sā'at-e hasht be sinemā miāyam.",
            meaning: "Agreed, I’ll come to the cinema at eight.",
            meaningTR: "Tamam, sekizde sinemaya geleceğim."
        ),
        "p12s7": ReadingReply(
            source: "اگر وقت داری، ساعت هشت در خانه؟ قبول، می‌آیم.",
            prompt: "You’re the host. How would you confirm you’ll be home at that time?",
            promptTR: "Ev sahibi sensin. O saatte evde olacağını nasıl doğrularsın?",
            text: "ساعت هشت در خانه هستم.",
            latin: "sā'at-e hasht dar khāne hastam.",
            meaning: "I’ll be home at eight.",
            meaningTR: "Sekizde evde olacağım."
        ),
        "p13s3": ReadingReply(
            source: "۱ کیلو بادام و ۲ عدد سیب می‌خواهم.",
            prompt: "You only need the almonds. How would you order the same weight?",
            promptTR: "Sana sadece badem gerekiyor. Aynı miktarda bademi nasıl istersin?",
            text: "فقط ۱ کیلو بادام می‌خواهم.",
            latin: "faghat yek kilo bādām mikhāham.",
            meaning: "I’d like just 1 kilo of almonds.",
            meaningTR: "Sadece 1 kilo badem istiyorum."
        ),
        "p13s7": ReadingReply(
            source: "۱ عدد سیب برای من و ۲ کیلو برای خانه.",
            prompt: "You’re buying only the apples for home. How would you ask for the right amount?",
            promptTR: "Yalnızca eve gidecek elmaları alıyorsun. Doğru miktarı nasıl istersin?",
            text: "برای خانه ۲ کیلو سیب می‌خواهم.",
            latin: "barāye khāne do kilo sib mikhāham.",
            meaning: "I’d like 2 kilos of apples for home.",
            meaningTR: "Eve 2 kilo elma istiyorum."
        ),
        "p14s3": ReadingReply(
            source: "به‌جای نان سنگک، ۲ عدد نان بربری می‌خواهم.",
            prompt: "You’re the baker. How would you say you have just one loaf of the requested kind?",
            promptTR: "Fırıncı sensin. İstenen ekmekten yalnızca bir tane kaldığını nasıl söylersin?",
            text: "فقط ۱ عدد نان بربری داریم.",
            latin: "faghat yek adad nān-e barbari dārim.",
            meaning: "We have just 1 loaf of barbari.",
            meaningTR: "Sadece 1 tane barbari ekmeğimiz var."
        ),
        "p14s7": ReadingReply(
            source: "نان بربری تمام شده است. نان سنگک می‌خواهی؟",
            prompt: "You only want the original bread. How would you politely decline the alternative?",
            promptTR: "Sadece ilk istediğin ekmeği alacaksın. Önerilen ekmeği kibarca nasıl reddedersin?",
            text: "نه، ممنون. فقط نان بربری می‌خواهم.",
            latin: "na, mamnun. faghat nān-e barbari mikhāham.",
            meaning: "No, thanks. I only want barbari.",
            meaningTR: "Hayır, teşekkürler. Sadece barbari ekmeği istiyorum."
        ),
        "p15s3": ReadingReply(
            source: "غذای ظهر با آب است. چای را جدا سفارش دهید.",
            prompt: "You’d like a tea with lunch too. How would you ask for it?",
            promptTR: "Öğle yemeğinin yanında çay da istiyorsun. Nasıl söylersin?",
            text: "چای هم می‌خواهم، ممنون.",
            latin: "chāy ham mikhāham, mamnun.",
            meaning: "I’d like tea too, thanks.",
            meaningTR: "Çay da istiyorum, teşekkürler."
        ),
        "p15s7": ReadingReply(
            source: "صبحانه: نان و پنیر با شیر. چای را جدا سفارش دهید.",
            prompt: "You’d prefer tea to the included drink. How would you ask to switch?",
            promptTR: "Kahvaltıdaki içeceğin yerine çay istiyorsun. Nasıl söylersin?",
            text: "به‌جای شیر چای می‌خواهم.",
            latin: "be jāye shir chāy mikhāham.",
            meaning: "I’d like tea instead of milk.",
            meaningTR: "Süt yerine çay istiyorum."
        ),
        "p16s3": ReadingReply(
            source: "سفارش: ۲ نان و ۱ سیب. تحویل: ۲ نان.",
            prompt: "How would you remind the seller what else you ordered?",
            promptTR: "Satıcıya başka ne sipariş ettiğini nasıl hatırlatırsın?",
            text: "من ۱ سیب هم سفارش دادم.",
            latin: "man yek sib ham sefāresh dādam.",
            meaning: "I ordered one apple too.",
            meaningTR: "Bir elma da sipariş etmiştim."
        ),
        "p16s7": ReadingReply(
            source: "سفارش: ۱ سیب و ۲ بطری آب. تحویل: ۱ سیب و ۱ بطری آب.",
            prompt: "How would you tell the seller how many bottles you ordered?",
            promptTR: "Satıcıya sipariş ettiğin şişe sayısını nasıl söylersin?",
            text: "من ۲ بطری آب سفارش دادم.",
            latin: "man do botri āb sefāresh dādam.",
            meaning: "I ordered two bottles of water.",
            meaningTR: "İki şişe su sipariş ettim."
        ),
    ]
}

public extension LearnerProgress {
    /// An old graduate starts with a reply. Reopening without finishing never
    /// changes what will be shown, even after a restart or subscription change.
    func replyPractice(for reading: ReadingPassage) -> ReadingReply? {
        guard !detailReplayNext.contains(reading.id), canRead(reading, hasPlus: false) else { return nil }
        return ReadingReply.forPassage(reading)
    }

    /// Rotate the question only on Done. Compare the displayed sample with the
    /// saved turn so a duplicate callback cannot immediately rotate back.
    @discardableResult
    mutating func finishReplay(_ reading: ReadingPassage, showing reply: ReadingReply?) -> Bool {
        guard canRead(reading, hasPlus: false),
              let expected = ReadingReply.forPassage(reading) else { return false }
        if let reply {
            guard reply == expected else { return false }
            return detailReplayNext.insert(reading.id).inserted
        }
        return detailReplayNext.remove(reading.id) != nil
    }
}
