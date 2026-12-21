import Foundation

/// A second question for the same written message, with a short explanation
/// to show after the learner reveals the meaning. No new audio keys.
public struct ReadingFocus: Sendable, Equatable {
    public let quote: String
    public let note: String
    public let noteTR: String
    public let replayPrompt: String
    public let replayPromptTR: String

    public static func forPassage(_ reading: ReadingPassage) -> ReadingFocus? {
        guard let focus = byID[reading.id], reading.text.contains(focus.quote) else { return nil }
        return focus
    }

    private static let byID: [String: ReadingFocus] = [
        // A tea invitation
        "p01s1": ReadingFocus(
            quote: "خاله جان",
            note: "After “aunt”, jān adds affection. In conversation it often sounds like jun.",
            noteTR: "Jān, hitaba “teyzeciğim” sözündeki sıcaklığı katar. Konuşmada sıkça jun olur.",
            replayPrompt: "Which word makes the greeting more affectionate?",
            replayPromptTR: "Teyzeye seslenirken hangi kelime hitaba sıcaklık katıyor?"
        ),
        "p01s4": ReadingFocus(
            quote: "عمو جان",
            note: "The greeting is for Dad’s brother. Dad is invited to come along.",
            noteTR: "Mesaj babanın erkek kardeşine, yani amcaya yazılmış. Baba da davetli.",
            replayPrompt: "Which relative is this message addressed to?",
            replayPromptTR: "Bu mesaj hangi akrabaya yazılmış?"
        ),
        "p01s2": ReadingFocus(
            quote: "فقط",
            note: "This means “only”. The word that follows names the one drink to bring.",
            noteTR: "“Sadece” anlamına gelir. Hemen ardından istenen tek içeceğin adı geliyor.",
            replayPrompt: "Which word tells you one drink is enough?",
            replayPromptTR: "Tek bir içeceğin yeteceğini hangi kelimeden anlıyorsun?"
        ),
        "p01s5": ReadingFocus(
            quote: "با قند",
            note: "This means “with a sugar cube”. The guest turns down the sugar.",
            noteTR: "“Kesme şekerle” demek. Misafir çayını şekersiz istiyor.",
            replayPrompt: "What can you leave off the tray?",
            replayPromptTR: "Tepsiden neyi çıkarabilirsin?"
        ),
        "p01s3": ReadingFocus(
            quote: "نان",
            note: "Bread appears in both lines. Written nān becomes nun in everyday Tehran speech.",
            noteTR: "Ekmek iki cümlede de geçiyor. Yazıdaki nān, Tahran konuşmasında nun olur.",
            replayPrompt: "Which food appears in both the offer and the reply?",
            replayPromptTR: "Hem teklifte hem cevapta hangi yiyecek geçiyor?"
        ),
        "p01s6": ReadingFocus(
            quote: "می‌آیی",
            note: "This verb asks if Mom will come. Her “no, thanks” declines the invitation.",
            noteTR: "Bu fiille anneye “gelir misin?” diye soruluyor. Anne daveti geri çeviriyor.",
            replayPrompt: "What is Mom being invited to do?",
            replayPromptTR: "Anneden ne yapması isteniyor?"
        ),
        "p01s7": ReadingFocus(
            quote: "آب و شیر",
            note: "The middle letter means “and”. Here it sounds like o, joining water and milk.",
            noteTR: "Ortadaki harf “ve” demek. Su ile sütü birbirine bağlıyor ve “o” diye okunuyor.",
            replayPrompt: "Which two drinks were offered at first?",
            replayPromptTR: "Başta hangi iki içecek teklif edildi?"
        ),

        // Time and place
        "p02s1": ReadingFocus(
            quote: "جمعه",
            note: "The first word fixes the day as Friday. The arrival time is still open.",
            noteTR: "İlk kelimeden günün cuma olduğunu öğreniyoruz. Geliş saati henüz belli değil.",
            replayPrompt: "Which day is already settled?",
            replayPromptTR: "Hangi gün için plan yapılıyor?"
        ),
        "p02s4": ReadingFocus(
            quote: "با مامان",
            note: "Look for bā, meaning “with”. The next word tells you Mom is coming too.",
            noteTR: "Bā, “ile” demek. Ardından gelen kelimeden annenin de geleceğini anlıyoruz.",
            replayPrompt: "Who is coming with Dad?",
            replayPromptTR: "Babayla birlikte kim geliyor?"
        ),
        "p02s2": ReadingFocus(
            quote: "می‌آیم",
            note: "The final m signals “I”. The sender is saying when they’ll arrive.",
            noteTR: "Fiilin sonundaki m, “ben” anlamı katar. Mesajı yazan kendi gelişini anlatıyor.",
            replayPrompt: "Whose arrival does the last word describe?",
            replayPromptTR: "Son kelime kimin geleceğini anlatıyor?"
        ),
        "p02s5": ReadingFocus(
            quote: "به باغ",
            note: "The short word be means “to” here. It points to the garden as the destination.",
            noteTR: "Burada be, “bahçeye” kelimesindeki yönelme ekiyle aynı işi görüyor.",
            replayPrompt: "Which little word points to the destination?",
            replayPromptTR: "Hangi kısa kelime gidilecek yere işaret ediyor?"
        ),
        "p02s3": ReadingFocus(
            quote: "برای چای",
            note: "Barāye means “for”. The next word tells you the visit is for tea.",
            noteTR: "Barāye, “için” demek. Sonraki kelimeden davetin çay için olduğunu anlıyoruz.",
            replayPrompt: "What is the visit for?",
            replayPromptTR: "Misafir ne için davet ediliyor?"
        ),
        "p02s6": ReadingFocus(
            quote: "جمعه ساعت دو",
            note: "The guest picks a time in the reply. They’ll come at two on Friday.",
            noteTR: "Gün ve saati misafir cevabında söylüyor. Cuma günü saat ikide gelecek.",
            replayPrompt: "Who suggests the day and time, the host or the guest?",
            replayPromptTR: "Gün ve saati kim öneriyor, ev sahibi mi misafir mi?"
        ),
        "p02s7": ReadingFocus(
            quote: "با بابا",
            note: "Bā means “with”. Dad will be going to the market with the sender.",
            noteTR: "Bā, “ile” demek. Mesajı yazan kişi pazara babasıyla gelecek.",
            replayPrompt: "Is the sender talking to Dad or bringing him along?",
            replayPromptTR: "Mesajı yazan kişi babasına mı sesleniyor, babasıyla mı geliyor?"
        ),

        // Travel updates
        "p03s1": ReadingFocus(
            quote: "هستم",
            note: "This last word means “I am”. The sender is describing their own journey.",
            noteTR: "Bu son kelime, “yoldayım” sözündeki “ben” anlamını veriyor.",
            replayPrompt: "Which word tells you it’s the sender’s own journey?",
            replayPromptTR: "Mesajı yazanın kendinden söz ettiğini hangi kelimeden anlıyorsun?"
        ),
        "p03s4": ReadingFocus(
            quote: "هنوز",
            note: "This means “still”. Mom’s journey is in progress.",
            noteTR: "“Hâlâ” demek. Annenin yolculuğunun sürdüğünü gösteriyor.",
            replayPrompt: "Which word tells you the journey is still going on?",
            replayPromptTR: "Yolculuğun sürdüğünü hangi kelimeden anlıyorsun?"
        ),
        "p03s2": ReadingFocus(
            quote: "همین حالا",
            note: "With “I arrived”, these words tell you it happened just a moment ago.",
            noteTR: "Bu iki kelime “vardım” fiiliyle birlikte varışın az önce olduğunu anlatıyor.",
            replayPrompt: "Which two words tell you how recently this happened?",
            replayPromptTR: "Olayın ne kadar yeni olduğunu hangi iki kelimeden anlıyorsun?"
        ),
        "p03s5": ReadingFocus(
            quote: "با مامان",
            note: "The verb says “I arrived”. This phrase adds “with Mom”, so two people arrived.",
            noteTR: "Fiil “vardım” demek. “Annemle” ifadesinden iki kişinin vardığını anlıyoruz.",
            replayPrompt: "How many people made the trip together?",
            replayPromptTR: "Kaç kişi birlikte yolculuk etmiş?"
        ),
        "p03s3": ReadingFocus(
            quote: "بابا هنوز در راه است",
            note: "The second sentence switches to Dad. He’s still on his way.",
            noteTR: "İkinci cümlede konu babaya geçiyor. O hâlâ yolda.",
            replayPrompt: "Whose journey is still in progress?",
            replayPromptTR: "Kimin yolculuğu henüz bitmedi?"
        ),
        "p03s6": ReadingFocus(
            quote: "من",
            note: "This means “I”. The second sentence shifts from Dad to the sender.",
            noteTR: "“Ben” anlamına geliyor. İkinci cümlede mesajı yazan kişi kendinden söz ediyor.",
            replayPrompt: "Which word shifts the focus back to the sender?",
            replayPromptTR: "Hangi kelimeyle mesajı yazan kişi kendinden söz etmeye başlıyor?"
        ),
        "p03s7": ReadingFocus(
            quote: "با بابا",
            note: "“With Dad” goes with “I got home”. Two people have already arrived.",
            noteTR: "“Babamla” sözünden eve iki kişinin birlikte vardığını anlıyoruz.",
            replayPrompt: "Which two people got home together?",
            replayPromptTR: "Eve hangi iki kişi birlikte varmış?"
        ),

        // Changes of plan
        "p04s1": ReadingFocus(
            quote: "امروز نمی‌توانم بیایم",
            note: "“I can’t come today” rules out today. Tomorrow is still a suggestion.",
            noteTR: "“Bugün gelemem” sözüyle bugünkü plan iptal oluyor. Yarın henüz bir öneri.",
            replayPrompt: "Which day has the sender ruled out?",
            replayPromptTR: "Mesajı yazan kişi hangi gün gelemiyor?"
        ),
        "p04s4": ReadingFocus(
            quote: "چطور است",
            note: "“How about…?” invites Dad to respond. Friday is still a suggestion.",
            noteTR: "“Nasıl olur?” diye babasının fikrini soruyor. Cuma henüz bir öneri.",
            replayPrompt: "Can you mark the new date as confirmed yet?",
            replayPromptTR: "Yeni tarihi takvime kesinleşmiş olarak yazabilir misin?"
        ),
        "p04s2": ReadingFocus(
            quote: "به‌جای",
            note: "The time after “instead of” is the old one. Here it’s one o’clock.",
            noteTR: "“Yerine” anlamındaki bu ifadeden sonra eski saat geliyor. Burada saat bir.",
            replayPrompt: "Which expression introduces the old time?",
            replayPromptTR: "Hangi ifade eski saatin hemen önünde yer alıyor?"
        ),
        "p04s5": ReadingFocus(
            quote: "به‌جای بازار",
            note: "“Instead of the market” points to the destination that changed.",
            noteTR: "“Pazar yerine” ifadesi, önceki planda gidilecek yerin pazar olduğunu anlatıyor.",
            replayPrompt: "Where was the sender originally planning to go?",
            replayPromptTR: "Mesajı yazan kişi ilk başta nereye gitmeyi planlıyordu?"
        ),
        "p04s3": ReadingFocus(
            quote: "به‌جای امروز",
            note: "“Instead of today” names the original day. The invitation suggests a new one.",
            noteTR: "“Bugün yerine” sözü ilk planın bugün için yapıldığını gösteriyor.",
            replayPrompt: "Which day was tea originally planned for?",
            replayPromptTR: "İlk plana göre çay hangi gün içilecekti?"
        ),
        "p04s6": ReadingFocus(
            quote: "به‌جای چای",
            note: "“Instead of tea” tells you which drink the speaker is turning down.",
            noteTR: "“Çay yerine” sözünden kişinin çaydan vazgeçtiğini anlıyoruz.",
            replayPrompt: "Which drink is being replaced?",
            replayPromptTR: "Hangi içecekten vazgeçiliyor?"
        ),
        "p04s7": ReadingFocus(
            quote: "ساعت یک",
            note: "One o’clock replaces two. The meeting moves an hour earlier.",
            noteTR: "Yeni saat bir, eski saat iki. Buluşma bir saat öne alınıyor.",
            replayPrompt: "How much earlier or later should you arrive?",
            replayPromptTR: "Buluşma saati ne kadar öne ya da geriye alındı?"
        ),
        "p05s1": ReadingFocus(
            quote: "خاله",
            note: "Khāle is your mother’s sister. Amme is your father’s sister.",
            noteTR: "Khāle annenin kız kardeşi, amme ise babanın kız kardeşi demek.",
            replayPrompt: "Which side of the family is this aunt from?",
            replayPromptTR: "Bu akraba anne tarafından mı, baba tarafından mı?"
        ),
        "p05s4": ReadingFocus(
            quote: "مامان هم",
            note: "Ham follows Mom and means “too”. Someone else is already expected.",
            noteTR: "Ham, “de” anlamı katıyor. Mamān ham ifadesi “annem de” demek.",
            replayPrompt: "Which word means “too” here?",
            replayPromptTR: "Burada hangi kelime “de” anlamı katıyor?"
        ),
        "p05s2": ReadingFocus(
            quote: "منتظر ماست",
            note: "Mā means “we”. Here it tells you she’s waiting for us.",
            noteTR: "Mā “biz” demek. Burada halanın bizi beklediğini gösteriyor.",
            replayPrompt: "Who is she waiting for?",
            replayPromptTR: "Hala kimi bekliyor?"
        ),
        "p05s5": ReadingFocus(
            quote: "از بازار",
            note: "Az means “from”. The market is where they started.",
            noteTR: "Az, “pazardan” kelimesindeki “-dan” gibi çıkış yerini gösteriyor.",
            replayPrompt: "Where are they coming from?",
            replayPromptTR: "İkisi nereden geliyor?"
        ),
        "p05s3": ReadingFocus(
            quote: "جمعه",
            note: "The first word gives the day, Friday. There’s no time in this invitation.",
            noteTR: "İlk kelime cuma gününü belirtiyor. Davette saat bilgisi yok.",
            replayPrompt: "What can you put on your calendar, and what’s missing?",
            replayPromptTR: "Davette gün ve saatle ilgili hangi bilgi eksik?"
        ),
        "p05s6": ReadingFocus(
            quote: "این بار",
            note: "These two words mean “this time”. The invitation suggests a change of routine.",
            noteTR: "Bu iki kelime “bu kez” demek. Daveti yapan kişi bir değişiklik öneriyor.",
            replayPrompt: "Which words suggest this visit may be different?",
            replayPromptTR: "Ziyaretin bu kez farklı olabileceğini hangi iki kelimeden anlıyorsun?"
        ),
        "p05s7": ReadingFocus(
            quote: "عمه هنوز در راه است",
            note: "Amme is Dad’s sister. The first sentence says she’s still on the way.",
            noteTR: "Amme, babanın kız kardeşi. İlk cümlede halanın hâlâ yolda olduğu söyleniyor.",
            replayPrompt: "Which aunt hasn’t arrived yet?",
            replayPromptTR: "Henüz gelmeyen akraba anne tarafından mı, baba tarafından mı?"
        ),
        "p06s1": ReadingFocus(
            quote: "خواهرم",
            note: "Khāhar means “sister”. The ending -am makes it “my sister”.",
            noteTR: "Khāhar “kız kardeş” demek. Sonundaki -am, “kız kardeşim” anlamı katıyor.",
            replayPrompt: "What tells you this is the writer’s own sister?",
            replayPromptTR: "Yazanın kendi kız kardeşinden söz ettiğini hangi ek gösteriyor?"
        ),
        "p06s4": ReadingFocus(
            quote: "برادرم",
            note: "The -am in barādaram means “my”. Dar bāgh tells us where, in the garden.",
            noteTR: "Barādaram sözcüğündeki -am “benim” demek. Dar bāgh ise “bahçede” anlamına gelir.",
            replayPrompt: "Where was this photo taken?",
            replayPromptTR: "Bu fotoğraf nerede çekildi?"
        ),
        "p06s2": ReadingFocus(
            quote: "خواهرش",
            note: "The ending -ash points back to Mom. Her sister is the writer’s aunt.",
            noteTR: "Sondaki -ash anneye gönderme yapıyor. Annenin kız kardeşi, yazanın teyzesi.",
            replayPrompt: "How is the woman beside Mom related to the writer?",
            replayPromptTR: "Annenin yanındaki kadın, notu yazan kişinin nesi oluyor?"
        ),
        "p06s5": ReadingFocus(
            quote: "یا",
            note: "Yā means “or”. It separates two possible answers.",
            noteTR: "Yā, “veya” anlamına gelir. Burada iki olasılığı ayırıyor.",
            replayPrompt: "Which word separates the two possibilities?",
            replayPromptTR: "Hangi kelime iki ihtimali birbirinden ayırıyor?"
        ),
        "p06s3": ReadingFocus(
            quote: "دختر و پسر",
            note: "Dokhtar means “daughter” here and pesar means “son”. Both are the sister’s children.",
            noteTR: "Dokhtar burada “kızı”, pesar da “oğlu” demek. İkisi de yazanın yeğeni.",
            replayPrompt: "How are these two children related to each other?",
            replayPromptTR: "Bu iki çocuğun birbiriyle akrabalığı ne?"
        ),
        "p06s6": ReadingFocus(
            quote: "دخترش",
            note: "The ending -ash refers to the brother here. The girl is his daughter.",
            noteTR: "Buradaki -ash erkek kardeşi işaret ediyor. Bahçedeki kız onun kızı.",
            replayPrompt: "Whose daughter does the caption mention?",
            replayPromptTR: "Notta kimin kızından söz ediliyor?"
        ),
        "p06s7": ReadingFocus(
            quote: "پسر عمه",
            note: "He’s the son of Dad’s sister. He and his sister are both the writer’s cousins.",
            noteTR: "Halanın oğlu, yazanın baba tarafından kuzeni. Yanındaki kız kardeşi de öyle.",
            replayPrompt: "Which side of the family are these cousins on?",
            replayPromptTR: "Bu kuzenler ailenin hangi tarafından?"
        ),
        "p07s1": ReadingFocus(
            quote: "چه کسی",
            note: "This means “who”. The sender still needs someone to bring cheese.",
            noteTR: "“Kim” demek. Peyniri kimin getireceği henüz belli değil.",
            replayPrompt: "Which item still needs a volunteer?",
            replayPromptTR: "Hangi yiyeceği getirecek birini arıyorlar?"
        ),
        "p07s4": ReadingFocus(
            quote: "برای صبحانه",
            note: "This tells you the food is for breakfast. Sobhāne becomes sobhune in speech.",
            noteTR: "Bu ifade öğünün kahvaltı olduğunu gösteriyor. Konuşmada sobhāne, sobhune olur.",
            replayPrompt: "Which meal is the family planning?",
            replayPromptTR: "Aile hangi öğüne hazırlanıyor?"
        ),
        "p07s2": ReadingFocus(
            quote: "به‌جای مامان",
            note: "Mom follows “instead of”. She was going to bring the apples.",
            noteTR: "“Annemin yerine” ifadesi elmaların önce annenin sorumluluğunda olduğunu anlatıyor.",
            replayPrompt: "Who had the job in the original plan?",
            replayPromptTR: "İlk plana göre elmaları kim getirecekti?"
        ),
        "p07s5": ReadingFocus(
            quote: "به‌جای سیب",
            note: "The apples are being replaced. The same person is bringing something else.",
            noteTR: "“Elma yerine” sözü yiyeceğin değiştiğini gösteriyor. Getirecek kişi aynı.",
            replayPrompt: "Did the person change, or did the food change?",
            replayPromptTR: "Getirecek kişi mi değişti, yiyecek mi?"
        ),
        "p07s3": ReadingFocus(
            quote: "می‌آورم",
            note: "The ending -am means “I”. The sender takes both bread and cheese.",
            noteTR: "Sondaki -am eki “ben” anlamı katar. Ekmeği de peyniri de mesajı yazan getirecek.",
            replayPrompt: "How many items has the sender agreed to bring?",
            replayPromptTR: "Mesajı yazan kişi kaç şey getirmeyi üstlenmiş?"
        ),
        "p07s6": ReadingFocus(
            quote: "من می‌آورم",
            note: "The sender says “I’ll bring it”. They’ve already taken care of the water.",
            noteTR: "Mesajı yazan “Ben getireceğim” diyerek suyu üstleniyor.",
            replayPrompt: "Why can you leave water off your own list?",
            replayPromptTR: "Suyu neden kendi listenden çıkarabilirsin?"
        ),
        "p07s7": ReadingFocus(
            quote: "عمه",
            note: "Amme means Dad’s sister. She takes over the bread from her brother.",
            noteTR: "Amme “hala” demek. Ekmek getirme işini erkek kardeşinden devralıyor.",
            replayPrompt: "How is the person bringing bread related to Dad?",
            replayPromptTR: "Ekmeği getirecek kişi babanın nesi oluyor?"
        ),
        "p08s1": ReadingFocus(
            quote: "در باغ",
            note: "This means “in the garden”. The spoken version uses tu for “in”.",
            noteTR: "“Bahçede” demek. Konuşmada yer bildiren dar yerine tu kullanılıyor.",
            replayPrompt: "Where should you look for the family on Friday?",
            replayPromptTR: "Cuma günü aileyi nerede aramalısın?"
        ),
        "p08s4": ReadingFocus(
            quote: "باغ پدربزرگ",
            note: "Read bāgh-e pedarbozorg. The connecting -e tells you whose garden it is.",
            noteTR: "Bāgh-e pedarbozorg diye okunur. Aradaki -e bahçeyi sahibine bağlar.",
            replayPrompt: "Whose garden is the family meeting in?",
            replayPromptTR: "Aile kimin bahçesinde buluşuyor?"
        ),
        "p08s2": ReadingFocus(
            quote: "رسید",
            note: "This verb means “arrived”. It tells you Uncle is already at the garden.",
            noteTR: "Bu fiil “vardı” demek. Amcanın çoktan bahçeye ulaştığını gösteriyor.",
            replayPrompt: "Who’s already at the meeting place?",
            replayPromptTR: "Buluşma yerine kim çoktan varmış?"
        ),
        "p08s5": ReadingFocus(
            quote: "با بابا",
            note: "Bā means “with”. The sender and Dad are travelling together.",
            noteTR: "Bā “ile” demek. Mesajı yazan kişi babasıyla birlikte yolda.",
            replayPrompt: "Which two people are travelling together?",
            replayPromptTR: "Hangi iki kişi birlikte yola çıkmış?"
        ),
        "p08s3": ReadingFocus(
            quote: "نمی‌تواند بیاید",
            note: "This means “can’t come”. The first sentence explains the change of plans.",
            noteTR: "“Gelemiyor” demek. İlk cümle görev değişikliğinin nedenini açıklıyor.",
            replayPrompt: "Why was the job passed to someone else?",
            replayPromptTR: "Bu işi neden başka biri üstlendi?"
        ),
        "p08s6": ReadingFocus(
            quote: "سیب دارد",
            note: "Dārad means “has”. Grandpa already has apples there.",
            noteTR: "Dārad “var” anlamı veriyor. Dedenin bahçesinde zaten elma var.",
            replayPrompt: "What can you skip buying on the way, and why?",
            replayPromptTR: "Yolda ne satın almana gerek yok, neden?"
        ),
        "p08s7": ReadingFocus(
            quote: "خواهرم",
            note: "The ending -am means “my”. It’s the sender’s sister who takes over the tea.",
            noteTR: "Sondaki -am eki “benim” demek. Çayı getirecek kişi mesajı yazanın kız kardeşi.",
            replayPrompt: "Whose sister is taking over the tea?",
            replayPromptTR: "Çayı getirme işini üstlenen kişi kimin kız kardeşi?"
        ),
        "p09s1": ReadingFocus(
            quote: "شما",
            note: "Shomā can address a group or show respect to one person, here the professor.",
            noteTR: "Shomā bir gruba da söylenebilir. Burada tek bir hocaya saygıyla sesleniliyor.",
            replayPrompt: "Does this invitation have to be for several people?",
            replayPromptTR: "Bu davet mutlaka birden fazla kişiye mi gönderilmiş?"
        ),
        "p09s4": ReadingFocus(
            quote: "دو نفر",
            note: "Do nafar means “two people”. It tells you that shomā is plural here.",
            noteTR: "Do nafar “iki kişi” demek. Burada shomā kelimesinin çoğul olduğunu gösteriyor.",
            replayPrompt: "Which two words tell you that “you” is plural?",
            replayPromptTR: "“Siz” sözünün çoğul olduğunu hangi iki kelime gösteriyor?"
        ),
        "p09s2": ReadingFocus(
            quote: "می‌آیی",
            note: "The ending -i goes with to, the familiar form of “you” for one person.",
            noteTR: "Fiilin sonundaki -i, “sen” hitabına karşılık geliyor.",
            replayPrompt: "Which ending on the verb matches the familiar “you”?",
            replayPromptTR: "Fiilin sonundaki hangi ses “sen” hitabıyla eşleşiyor?"
        ),
        "p09s5": ReadingFocus(
            quote: "عزیزم",
            note: "Azizam means “my dear”. It adds warmth to the question.",
            noteTR: "Azizam, “canım” anlamında bir hitap. Soruya sıcaklık katıyor.",
            replayPrompt: "Which word makes the invitation affectionate?",
            replayPromptTR: "Davette hangi kelime sevgi ifade ediyor?"
        ),
        "p09s3": ReadingFocus(
            quote: "فردا هم",
            note: "Fardā means “tomorrow”. Ham adds “as well”, so the question is about another day.",
            noteTR: "Fardā “yarın” demek. Ham eklenince “yarın da” oluyor.",
            replayPrompt: "Which day does the professor need to check?",
            replayPromptTR: "Hocanın hangi gün için takvimine bakması gerekiyor?"
        ),
        "p09s6": ReadingFocus(
            quote: "خوب است؟",
            note: "The writer asks if the time works. The professor hasn’t confirmed it yet.",
            noteTR: "Yazan kişi saatin uygun olup olmadığını soruyor. Hoca henüz onay vermemiş.",
            replayPrompt: "Can you mark the meeting as confirmed yet?",
            replayPromptTR: "Buluşmayı takvime kesinleşmiş olarak yazabilir misin?"
        ),
        "p09s7": ReadingFocus(
            quote: "تو با من",
            note: "To is the familiar “you”. Bā man means “with me”.",
            noteTR: "To, samimi “sen” hitabı. Bā man ise “benimle” demek.",
            replayPrompt: "Which two words mean “with me”?",
            replayPromptTR: "Hangi iki kelime “benimle” anlamına geliyor?"
        ),
        "p10s1": ReadingFocus(
            quote: "برای تو",
            note: "Barāye to means “for you”. In everyday speech you may hear vāse to.",
            noteTR: "Barāye to “senin için” demek. Konuşurken vāse to da duyabilirsin.",
            replayPrompt: "Which two words point to the intended recipient?",
            replayPromptTR: "Çiçeğin kime gideceğini hangi iki kelime gösteriyor?"
        ),
        "p10s4": ReadingFocus(
            quote: "خواهرت",
            note: "The ending -at makes this “your sister”. The sender is talking about your family.",
            noteTR: "Sondaki -at, “kız kardeşin” anlamını veriyor. Söz edilen kişi senin ailenden.",
            replayPrompt: "Which ending tells you whose sister this is?",
            replayPromptTR: "Kimin kız kardeşi olduğunu hangi ek gösteriyor?"
        ),
        "p10s2": ReadingFocus(
            quote: "دلم برایت تنگ شده",
            note: "The first sentence means “I miss you”. The writer is the one feeling the longing.",
            noteTR: "İlk cümle “Seni özledim” demek. Özlem duyan kişi mesajı yazan.",
            replayPrompt: "What feeling does the writer share before saying thanks?",
            replayPromptTR: "Yazan kişi teşekkür etmeden önce hangi duygusunu paylaşıyor?"
        ),
        "p10s5": ReadingFocus(
            quote: "خیلی",
            note: "Kheyli means “very” or “a lot”. Here it makes the thanks more emphatic.",
            noteTR: "Kheyli “çok” demek. Burada teşekkürün gücünü artırıyor.",
            replayPrompt: "Which word adds emphasis to the thank-you?",
            replayPromptTR: "Teşekkürü hangi kelime güçlendiriyor?"
        ),
        "p10s3": ReadingFocus(
            quote: "فرستادم",
            note: "The ending -am identifies the sender as “I”. The person who wrote the note sent it.",
            noteTR: "Sondaki -am “ben” anlamını veriyor. Kitabı gönderen, notu yazan kişi.",
            replayPrompt: "What tells you the writer sent the book personally?",
            replayPromptTR: "Kitabı notu yazan kişinin gönderdiğini hangi fiilden anlıyorsun?"
        ),
        "p10s6": ReadingFocus(
            quote: "امروز",
            note: "Emruz means “today”. It tells you when your support mattered.",
            noteTR: "Emruz “bugün” demek. Mesajı yazan kişi bugünkü desteğine teşekkür ediyor.",
            replayPrompt: "Which word tells you when you helped?",
            replayPromptTR: "Ne zaman destek verdiğini hangi kelimeden anlıyorsun?"
        ),
        "p10s7": ReadingFocus(
            quote: "مادرم",
            note: "The ending -am means “my”. It’s the writer’s own mother.",
            noteTR: "Sondaki -am burada “annem” anlamını veriyor. Söz edilen, yazanın kendi annesi.",
            replayPrompt: "Whose mother is mentioned?",
            replayPromptTR: "Sözü geçen anne kimin annesi?"
        ),
        "p11s1": ReadingFocus(
            quote: "اگر وقت داری",
            note: "This means “if you have time”. The movie depends on your availability.",
            noteTR: "“Vaktin varsa” demek. Sinema planı senin müsait olmana bağlı.",
            replayPrompt: "What would make the after-work plan possible?",
            replayPromptTR: "İş çıkışındaki plan hangi koşula bağlı?"
        ),
        "p11s4": ReadingFocus(
            quote: "نمی‌توانم",
            note: "The ending -am points to the sender. They’re the one who can’t make it.",
            noteTR: "Fiilin sonundaki -am, “ben” anlamı katar. Gelemeyen kişi mesajı yazan.",
            replayPrompt: "Which of you is busy before work?",
            replayPromptTR: "İşten önce hanginizin vakti yok?"
        ),
        "p11s2": ReadingFocus(
            quote: "تو فقط",
            note: "These words mean “you only”. The person receiving the message has one option.",
            noteTR: "“Sen sadece” diye başlayan cümlede mesajı alan kişinin tek seçeneği var.",
            replayPrompt: "Who has the tighter schedule?",
            replayPromptTR: "Kimin programı daha az esnek?"
        ),
        "p11s5": ReadingFocus(
            quote: "تا ساعت دو",
            note: "Tā means “until”. From one until two you’d have one hour together.",
            noteTR: "Tā, “kadar” demek. Saat birden ikiye kadar birlikte bir saatiniz var.",
            replayPrompt: "Which word marks the end of the free time?",
            replayPromptTR: "Boş vaktin bitişini hangi kelime gösteriyor?"
        ),
        "p11s3": ReadingFocus(
            quote: "با من",
            note: "This means “with me”. The person who sent the invitation will be going too.",
            noteTR: "“Benimle” demek. Daveti gönderen kişi de filme gelecek.",
            replayPrompt: "Who would you see the film with?",
            replayPromptTR: "Filmi kiminle izleyeceksin?"
        ),
        "p11s6": ReadingFocus(
            quote: "کارم",
            note: "The -am on kār means “my”. It’s the sender’s work that needs to finish early.",
            noteTR: "Kār sözcüğünün sonundaki -am, “işim” anlamını verir. İş mesajı yazanın.",
            replayPrompt: "Whose work needs to finish early?",
            replayPromptTR: "Kimin işinin erken bitmesi gerekiyor?"
        ),
        "p11s7": ReadingFocus(
            quote: "تو فقط بعد از کار",
            note: "To means “you”. The after-work slot belongs to the reader.",
            noteTR: "To “sen” demek. İş çıkışında müsait olan kişi mesajı alan.",
            replayPrompt: "Which of you can meet after the shift?",
            replayPromptTR: "Vardiya bitince hanginiz buluşabilir?"
        ),
        "p12s1": ReadingFocus(
            quote: "ساعت هفت",
            note: "Haft means “seven”. The time comes right after the agreement.",
            noteTR: "Haft “yedi” demek. Onaydan hemen sonra buluşma saati veriliyor.",
            replayPrompt: "What time should you be there?",
            replayPromptTR: "Saat kaçta orada olmalısın?"
        ),
        "p12s4": ReadingFocus(
            quote: "برای شام",
            note: "Shām means “dinner”. The meal is clear even though the place is undecided.",
            noteTR: "Shām “akşam yemeği” demek. Yeri henüz belli olmasa da hangi öğün olduğu açık.",
            replayPrompt: "Which meal are they planning to share?",
            replayPromptTR: "Birlikte hangi öğünü yemeyi planlıyorlar?"
        ),
        "p12s2": ReadingFocus(
            quote: "ساعت هشت",
            note: "Hasht means “eight”. From seven to eight there’s an hour between arrivals.",
            noteTR: "Hasht “sekiz” demek. Yediyle sekiz arasında bir saat var.",
            replayPrompt: "How far apart are the two arrivals?",
            replayPromptTR: "İki kişinin varışları arasında ne kadar süre var?"
        ),
        "p12s5": ReadingFocus(
            quote: "اگر",
            note: "This means “if”. The sender is giving instructions in case of a delay.",
            noteTR: "“Eğer” demek. Mesajı yazan, gecikme ihtimaline karşı ne yapacağını söylüyor.",
            replayPrompt: "Do you know for sure that the sender will be late?",
            replayPromptTR: "Mesajı yazan kişinin geç kalacağı kesin mi?"
        ),
        "p12s3": ReadingFocus(
            quote: "نه",
            note: "This reply turns down the first suggestion, seven in the garden.",
            noteTR: "Bu cevap ilk öneriyi reddediyor. Yedide bahçede buluşmaktan vazgeçiliyor.",
            replayPrompt: "Which proposal did they turn down?",
            replayPromptTR: "Hangi öneri kabul edilmedi?"
        ),
        "p12s6": ReadingFocus(
            quote: "نیم ساعت دیرتر",
            note: "Nim means “half”. Add thirty minutes to seven to get seven thirty.",
            noteTR: "Nim “yarım” demek. Yediye yarım saat ekleyince yeni saat yedi buçuk oluyor.",
            replayPrompt: "By how much has the meeting moved?",
            replayPromptTR: "Buluşma ne kadar ertelendi?"
        ),
        "p12s7": ReadingFocus(
            quote: "اگر وقت داری",
            note: "At first the plan depends on having time. The final reply confirms it.",
            noteTR: "İlk teklif karşı tarafın müsait olmasına bağlı. Son cevapla plan kesinleşiyor.",
            replayPrompt: "What condition did the invitation start with?",
            replayPromptTR: "Davette ilk başta hangi koşul vardı?"
        ),
        "p13s1": ReadingFocus(
            quote: "۲ عدد",
            note: "The digit reads do, “two”. Adad counts individual items. In speech you hear tā.",
            noteTR: "Rakam do, yani “iki” diye okunur. Adad “adet” demek. Konuşmada tā da denir.",
            replayPrompt: "Which word on the label tells you to count the apples?",
            replayPromptTR: "Etikette hangi kelime elmaları tek tek sayacağını gösteriyor?"
        ),
        "p13s4": ReadingFocus(
            quote: "کافی است",
            note: "Kāfi means “enough”. The shopper is checking the quantity with Mom.",
            noteTR: "Kāfi “yeterli” demek. Alışveriş yapan kişi miktarı annesine soruyor.",
            replayPrompt: "Has Mom said that this amount is enough yet?",
            replayPromptTR: "Annesi bu miktarın yeterli olduğunu onaylamış mı?"
        ),
        "p13s2": ReadingFocus(
            quote: "۱ کیلو",
            note: "Both digits read yek, “one”. Kilo gives a weight, while adad counts items.",
            noteTR: "İki rakam da yek, yani “bir” diye okunur. Kilo ağırlığı, adad ise adedi gösterir.",
            replayPrompt: "The number appears twice. What changes after it?",
            replayPromptTR: "Aynı rakam iki kez geçiyor. Rakamdan sonra ne değişiyor?"
        ),
        "p13s5": ReadingFocus(
            quote: "دانه‌ای",
            note: "Dāne-i means “by the piece”. In conversation it often sounds like dune-i.",
            noteTR: "Dāne-i “taneyle” demek. Konuşmada dune-i biçimini de duyabilirsin.",
            replayPrompt: "Which word would you use if you wanted to pay per apple?",
            replayPromptTR: "Her elma için ayrı fiyat sorsan hangi kelimeyi kullanırsın?"
        ),
        "p13s3": ReadingFocus(
            quote: "۲ عدد سیب",
            note: "The second number goes with adad. Put two individual apples in the bag.",
            noteTR: "İkinci rakam adad ile kullanılmış. Poşete iki tane elma koymalısın.",
            replayPrompt: "What should you count out without using the scale?",
            replayPromptTR: "Tartmadan alacağın ürün hangisi, kaç tane gerekiyor?"
        ),
        "p13s6": ReadingFocus(
            quote: "کم داریم",
            note: "Kam dārim means “we’re short”. The number tells you how many more you need.",
            noteTR: "Kam dārim “eksiğimiz var” demek. Rakam kaç tane daha gerektiğini gösteriyor.",
            replayPrompt: "Does the number tell you how many apples the whole recipe calls for?",
            replayPromptTR: "Buradaki sayı tarifte gereken toplam elma sayısını mı gösteriyor?"
        ),
        "p13s7": ReadingFocus(
            quote: "برای من",
            note: "Barāye man means “for me”. The writer wants one apple set aside.",
            noteTR: "Barāye man “benim için” demek. Mesajı yazan kişi kendine bir elma ayırıyor.",
            replayPrompt: "How many apples should you hand directly to the writer?",
            replayPromptTR: "Mesajı yazan kişiye ayrıca kaç elma vermelisin?"
        ),
        "p14s1": ReadingFocus(
            quote: "نه نان بربری",
            note: "Na rules out the second bread, barbari. Both names follow nān, “bread”.",
            noteTR: "Na sözü ikinci ekmeği, yani barbariyi eliyor. Nān “ekmek” demek.",
            replayPrompt: "Which variety should you leave off the order?",
            replayPromptTR: "Hangi ekmeği siparişe eklememelisin?"
        ),
        "p14s4": ReadingFocus(
            quote: "تازه",
            note: "Tāze means “fresh”. Here it describes the sangak.",
            noteTR: "Tāze burada ekmeği anlatıyor. Türkçedeki “taze” ile aynı anlama geliyor.",
            replayPrompt: "What word describes the bread besides its name?",
            replayPromptTR: "Ekmeğin türü dışında hangi özelliği belirtiliyor?"
        ),
        "p14s2": ReadingFocus(
            quote: "فقط بربری داریم",
            note: "Faghat means “only”. Barbari is the one variety still available.",
            noteTR: "Faghat “sadece” demek. Fırında kalan tek ekmek çeşidi barbari.",
            replayPrompt: "What can you still take home from the bakery?",
            replayPromptTR: "Fırından hâlâ hangi ekmeği alıp eve götürebilirsin?"
        ),
        "p14s5": ReadingFocus(
            quote: "تا ساعت دو",
            note: "With a negative verb, tā sā’at-e do means you’ll have to wait until two.",
            noteTR: "Olumsuz fiille birlikte tā sā’at-e do, saat ikiye kadar bekleyeceğini anlatır.",
            replayPrompt: "What’s the earliest time the bread could be ready?",
            replayPromptTR: "Ekmek en erken saat kaçta hazır olabilir?"
        ),
        "p14s3": ReadingFocus(
            quote: "به‌جای نان سنگک",
            note: "Be jāye means “instead of”. The bread named right after it is being replaced.",
            noteTR: "Be jāye “yerine” demek. Hemen ardından adı geçen sangak siparişten çıkıyor.",
            replayPrompt: "Which bread was on the original order?",
            replayPromptTR: "İlk siparişte hangi ekmek vardı?"
        ),
        "p14s6": ReadingFocus(
            quote: "صف سمت چپ",
            note: "Saf means “line”. Samt-e chap tells you which side, the left.",
            noteTR: "Saf “sıra”, samt-e chap ise “sol taraf” demek. Soldaki sıraya girmelisin.",
            replayPrompt: "Which word means the line of people waiting?",
            replayPromptTR: "Bekleyen insanların oluşturduğu sıra hangi kelimeyle anlatılıyor?"
        ),
        "p14s7": ReadingFocus(
            quote: "می‌خواهی",
            note: "Mikhāhi means “do you want?”. The baker is waiting for you to decide.",
            noteTR: "Mikhāhi “ister misin” demek. Fırıncı kararını bekliyor.",
            replayPrompt: "Has the baker already changed your order or is it still up to you?",
            replayPromptTR: "Fırıncı siparişini değiştirmiş mi, yoksa karar sana mı kalmış?"
        ),
        "p15s1": ReadingFocus(
            quote: "نوشیدنی",
            note: "Nushidani means “drink”. The two options are water and tea.",
            noteTR: "Nushidani “içecek” demek. Bu başlığın altında su ve çay var.",
            replayPrompt: "Which heading should you look for if you’re thirsty?",
            replayPromptTR: "Susadıysan menüde hangi başlığı aramalısın?"
        ),
        "p15s4": ReadingFocus(
            quote: "گرم",
            note: "Garm means “hot”. The tea is listed under this heading.",
            noteTR: "Garm “sıcak” demek. Çay bu başlığın altında yer alıyor.",
            replayPrompt: "Which word tells you the tea is hot?",
            replayPromptTR: "Çayın sıcak olduğunu hangi kelimeden anlıyorsun?"
        ),
        "p15s2": ReadingFocus(
            quote: "جدا",
            note: "Jodā means “separately”. Ordering breakfast alone won’t get you milk.",
            noteTR: "Jodā “ayrıca” demek. Sadece kahvaltı sipariş edersen süt gelmez.",
            replayPrompt: "Which word tells you a separate order is needed?",
            replayPromptTR: "Ayrı sipariş gerektiğini hangi kelime gösteriyor?"
        ),
        "p15s5": ReadingFocus(
            quote: "یک نان",
            note: "Yek means “one”. The two of you will share one loaf.",
            noteTR: "Yek “bir” demek. İkiniz bir ekmeği paylaşacaksınız.",
            replayPrompt: "What will the two of you have to share?",
            replayPromptTR: "İkinizin paylaşacağı yiyecek hangisi?"
        ),
        "p15s3": ReadingFocus(
            quote: "چای را جدا سفارش دهید",
            note: "The second sentence asks you to order tea separately.",
            noteTR: "İkinci cümle çayı ayrıca sipariş etmen gerektiğini söylüyor.",
            replayPrompt: "What do you need to do if you’d also like tea?",
            replayPromptTR: "Yanında çay da içmek istiyorsan ne yapmalısın?"
        ),
        "p15s6": ReadingFocus(
            quote: "اگر چای نمی‌خواهی",
            note: "Agar means “if”. The switch depends on whether you want tea.",
            noteTR: "Agar “eğer” demek. İçeceğin değişmesi çay isteyip istemediğine bağlı.",
            replayPrompt: "Is the change of drink definite or conditional?",
            replayPromptTR: "İçeceğin değişeceği kesin mi, yoksa bir koşula mı bağlı?"
        ),
        "p15s7": ReadingFocus(
            quote: "نان و پنیر",
            note: "The word o links bread and cheese. Both come with breakfast.",
            noteTR: "Aradaki o sesi ekmekle peyniri birbirine bağlıyor. İkisi de kahvaltıya dahil.",
            replayPrompt: "What two foods are included before you add any extras?",
            replayPromptTR: "Ek sipariş vermeden hangi iki yiyeceği alabilirsin?"
        ),
        "p16s1": ReadingFocus(
            quote: "۲ بطری آب",
            note: "Botri means “bottle”. The last number counts bottles of water.",
            noteTR: "Botri “şişe” demek. Sondaki sayı su şişelerinin adedini gösteriyor.",
            replayPrompt: "What does the last number count?",
            replayPromptTR: "Siparişteki son sayı neyin adedini gösteriyor?"
        ),
        "p16s4": ReadingFocus(
            quote: "سفارش دادم",
            note: "Sefāresh dādam means “I ordered”. The original quantity is in the second sentence.",
            noteTR: "Sefāresh dādam “sipariş ettim” demek. İlk siparişin miktarı ikinci cümlede.",
            replayPrompt: "Which sentence gives the original order?",
            replayPromptTR: "İlk siparişin miktarını hangi cümleden öğreniyorsun?"
        ),
        "p16s2": ReadingFocus(
            quote: "تحویل",
            note: "Tahvil marks what arrived. The second list has one extra loaf.",
            noteTR: "Tahvil teslimatı gösteriyor. İkinci listede bir ekmek fazla.",
            replayPrompt: "Did you receive too many or too few, and by how much?",
            replayPromptTR: "Fazla mı gelmiş, eksik mi? Aradaki fark kaç tane?"
        ),
        "p16s5": ReadingFocus(
            quote: "عدد",
            note: "Adad counts individual items. Here it marks a single apple.",
            noteTR: "Adad tek tek sayılan ürünleri gösterir. Burada bir tane elma anlamında.",
            replayPrompt: "Which word tells you the delivery was counted by the piece?",
            replayPromptTR: "Teslimatın adetle sayıldığını hangi kelimeden anlıyorsun?"
        ),
        "p16s3": ReadingFocus(
            quote: "۲ نان",
            note: "The two loaves appear in both lists. The bread order is complete.",
            noteTR: "İki ekmek her iki listede de görünüyor. Ekmekler tam gelmiş.",
            replayPrompt: "Which part of the order was filled in full?",
            replayPromptTR: "Siparişin hangi kısmı eksiksiz gelmiş?"
        ),
        "p16s6": ReadingFocus(
            quote: "بدون نان",
            note: "Bedun means “without”. The seller is asking to send the package without bread.",
            noteTR: "Bedun “olmadan” demek. Satıcı paketi ekmeksiz göndermek için onay istiyor.",
            replayPrompt: "Which word means “without” in the seller’s question?",
            replayPromptTR: "Satıcının sorusundaki hangi kelime “olmadan” anlamı veriyor?"
        ),
        "p16s7": ReadingFocus(
            quote: "۱ سیب",
            note: "One apple was ordered and one arrived. Only the water count changed.",
            noteTR: "Bir elma sipariş edildi ve bir elma geldi. Sadece suyun adedi değişmiş.",
            replayPrompt: "Which item arrived in exactly the quantity ordered?",
            replayPromptTR: "Hangi ürünün sipariş ve teslim adedi aynı?"
        ),
    ]
}
