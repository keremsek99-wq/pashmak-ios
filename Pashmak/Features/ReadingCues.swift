import PashmakKit

/// Changes only the existing heading. Never show the answer before reveal.
enum ReadingCues {
    static func line(_ unit: Int) -> String {
        switch unit {
        case 1: return L.t("Who is with Dad?", "Babanın yanında kim var?")
        case 2: return L.t("Who is on the way?", "Kim yolda?")
        case 3: return L.t("What are they asking about?", "Neyin olup olmadığını soruyor?")
        case 4: return L.t("Who is being greeted?", "Kime selam veriliyor?")
        case 5: return L.t("Who is where?", "Kim nerede?")
        case 6: return L.t("What’s being offered, and to whom?", "Kime ne teklif ediliyor?")
        case 7: return L.t("What time of day is it?", "Günün hangi vakti?")
        case 8: return L.t("Try the verse one word at a time.", "Dizeyi kelime kelime oku.")
        default: return L.t("Read it in your head first.", "Önce içinden oku.")
        }
    }

    static func word(_ text: String, unit: Int) -> String {
        switch (unit, text) {
        case (1, "ما"), (1, "من"):
            return L.t("One person or more?", "Bir kişi mi, birden fazla mı?")
        case (2, "برادر"):
            return L.t("Where do the joins stop?", "Harfler nerede ayrılıyor?")
        case (2, "راه"):
            return L.t("Which letters stand apart?", "Hangi harfler ayrı duruyor?")
        case (2, "نان"), (4, "آسمان"), (5, "خانه"), (6, "جان"):
            return L.t("How would this sound in conversation?", "Sohbette nasıl söylenir?")
        case (3, "تو"), (3, "شما"):
            return L.t("How are you addressing them?", "Nasıl hitap ediyorsun?")
        case (4, "سلام"):
            return L.t("Say it as you read.", "Okurken sesli söyle.")
        case (5, "پدر"), (5, "پسر"):
            return L.t("Who in the family?", "Aileden kim?")
        case (6, "قند"):
            return L.t("What goes with the tea?", "Çayın yanında ne var?")
        case (7, "حال"), (7, "حالا"):
            return L.t("Look at the last letter.", "Son harfe dikkat et.")
        case (7, "صبح"), (8, "ظهر"):
            return L.t("What time of day?", "Günün hangi vakti?")
        case (8, "غذا"), (8, "حاضر"):
            return L.t("Which letter makes the z sound?", "Z sesini hangi harf veriyor?")
        default:
            return L.t("Read it in your head first.", "Önce içinden oku.")
        }
    }
}
