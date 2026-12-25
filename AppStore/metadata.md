# App Store listing: Pashmak

Text to paste into App Store Connect. Source of truth is `AppStore/listing.json`; `python3 scripts/check_listing.py` checks the limits.
Nothing here is submitted. Submission needs Kerem's explicit approval.

## Shared fields

- Support URL: https://keremsek99-wq.github.io/pashmak-ios/
- Privacy Policy URL: https://keremsek99-wq.github.io/pashmak-ios/privacy
- Terms (EULA): Apple standard EULA, plus https://keremsek99-wq.github.io/pashmak-ios/terms (linked in every description)
- Category: primary Education, secondary Reference
- Copyright: 2026 + the developer account name as it appears in App Store Connect
- Age rating: answer the questionnaire truthfully; every content question is None/No. Expected result 4+.
- App Privacy: Usage Data → Product Interaction; not linked to the user; not used for tracking; purpose App Functionality → no, Analytics → yes. Nothing else collected.
- Price: free download with in-app purchases.

## In-app purchases (create before the first submission)

| Product ID | Type | Reference name | Working price (Varsayım) | Notes |
|---|---|---|---|---|
| `com.keremsekerci.pashmak.yearly` | Auto-renewable, 1 year | Pashmak Plus Yearly | 39.99 USD | Introductory offer: free, 1 week. Family Sharing off (see below) |
| `com.keremsekerci.pashmak.monthly` | Auto-renewable, 1 month | Pashmak Plus Monthly | 7.99 USD | No offer. Family Sharing off (see below) |
| `com.keremsekerci.pashmak.lifetime` | Non-consumable | Pashmak Lifetime | 69.99 USD | Family Sharing off (see below) |

Subscription group: **Pashmak Plus** (yearly level 1, monthly level 2). Review screenshot for each product: the paywall (`shots/en-paywall.png` on the `shots/latest` branch, 1206×2622).

Family Sharing is off on all three products. Apple does not let it be switched off again once on, so it is Kerem's call; turning it on later is possible.

Screenshots: the required App Store Connect slot is now iPhone 6.1"/6.3" (1206×2622). `AppStore/screenshots/resize_63.py` makes that set from the 6.9" files.

| Locale | Group display name | Yearly / Monthly name | Lifetime name | Description (all three) |
|---|---|---|---|---|
| en-US | Pashmak Plus | Pashmak Plus | Pashmak Lifetime | Units 3 to 8: every letter and word |
| de-DE | Pashmak Plus | Pashmak Plus | Pashmak für immer | Lektion 3–8: alle Buchstaben und Wörter |
| tr | Pashmak Plus | Pashmak Plus | Pashmak Ömür Boyu | Ünite 3–8: tüm harfler ve kelimeler |
| ru | Pashmak Plus | Pashmak Plus | Pashmak навсегда | Разделы 3–8: все буквы и слова |
| es-ES | Pashmak Plus | Pashmak Plus | Pashmak para siempre | Unidades 3 a 8: todas las letras y palabras |
| es-MX | Pashmak Plus | Pashmak Plus | Pashmak para siempre | Unidades 3 a 8: todas las letras y palabras |
| fr-FR | Pashmak Plus | Pashmak Plus | Pashmak à vie | Unités 3 à 8 : toutes les lettres et tous les mots |

Country prices: start from the USD prices above with Apple's automatic equalization; a per-country decision (TR, RU storefronts) is Kerem's (release checklist item).

## English (U.S.) — primary · `en-US`

**Name (30/30)**  
`Pashmak: Learn Persian & Farsi`

**Subtitle (30/30)**  
`Alphabet, reading, first words`

**Promotional text (152/170)**  
Read your first Persian word in one minute. Then all 32 letters, joined tile by tile, with written and spoken Persian side by side. No streaks to break.

**Keywords (99/100)**  
`letters,script,iran,iranian,language,beginners,read,course,writing,vocabulary,lessons,nowruz,tehran`

**Description (2059/4000)**

```
Persian looks like one unbroken line until someone shows you where it breaks. بابا is two pairs of letters, and you can read it in your first minute.

Pashmak teaches you to read Persian (Farsi) from zero, in sessions of three to five minutes.

WHAT YOU LEARN
• All 32 letters, in the order that opens the most real words first. After unit 2 you can read 853 of the 20,000 most frequent Persian words.
• Every letter in its forms (alone, start, middle, end), and the eight letters that never join on their left
• 91 everyday words for family, travel, love and poetry
• Written and spoken Persian side by side: books write خانه, Tehran says خونه
• Eight real sentences, one at the end of each unit, ending with a line by Saadi

HOW A SESSION WORKS
• Meet two letters and their shapes
• Find them among look-alikes: ب پ ت ث differ only in their dots
• Build words tile by tile, right to left
• Read each word in your head first, then tap Show sound
• Letters you learned come back at the start of the next session

NO STREAKS
Every letter you learn becomes a glazed tile in your courtyard. When a tile is due for review it fades a little, and two minutes of re-glazing brings it back. Miss a day and nothing breaks.

YOUR NAME IN PERSIAN
Type your name, see it in Persian letters, and share it as a card.

FREE TO START
Units 1 and 2 (8 letters, 20 words) are free. Pashmak Plus opens units 3 to 8: yearly with a 7-day free trial, monthly, or a one-time lifetime purchase. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Manage them in your Apple ID settings.

THE VOICES
Words, sentences and all 112 readings are read by two AI-generated Persian voices (neural text-to-speech), the readings in both written and spoken form. They are not recordings of people. Listening practice uses individual words.

PRIVATE
No account and no ads. Your progress stays on your iPhone.

Terms of Use: https://keremsek99-wq.github.io/pashmak-ios/terms
Privacy Policy: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## German · `de-DE`

**Name (30/30)**  
`Pashmak: Persisch-Farsi lernen`  
App Store Connect refused `Pashmak: Persisch lernen` on 25.12.2026 (name already in use).

**Subtitle (30/30)**  
`Farsi: Alphabet, Lesen, Wörter`

**Promotional text (165/170)**  
Lies dein erstes persisches Wort in einer Minute. Dann alle 32 Buchstaben, Kachel für Kachel verbunden, Schrift- und Alltagssprache nebeneinander. Ohne Serien-Druck.

**Keywords (97/100)**  
`persische,schrift,buchstaben,iran,sprache,anfänger,vokabeln,schreiben,nowruz,teheran,kurs,lektion`

**Description (2394/4000)**

```
Persisch sieht aus wie eine einzige durchgehende Linie, bis dir jemand zeigt, wo sie abbricht. بابا besteht aus zwei Buchstabenpaaren, und du kannst es in deiner ersten Minute lesen.

Pashmak bringt dir bei, Persisch (Farsi) von null an zu lesen, in Einheiten von drei bis fünf Minuten.

WAS DU LERNST
• Alle 32 Buchstaben, in der Reihenfolge, die am schnellsten echte Wörter öffnet. Nach Lektion 2 kannst du 853 der 20.000 häufigsten persischen Wörter lesen.
• Jeden Buchstaben in seinen Formen (allein, am Anfang, in der Mitte, am Ende) und die acht Buchstaben, die sich nie nach links verbinden
• 91 Alltagswörter rund um Familie, Reisen, Liebe und Poesie
• Schrift- und Umgangssprache nebeneinander: Bücher schreiben خانه, in Teheran sagt man خونه
• Acht echte Sätze, einen am Ende jeder Lektion, zuletzt eine Zeile von Saadi

SO LÄUFT EINE EINHEIT AB
• Lerne zwei Buchstaben und ihre Formen kennen
• Finde sie zwischen ähnlichen Zeichen: ب پ ت ث unterscheiden sich nur durch ihre Punkte
• Baue Wörter Kachel für Kachel, von rechts nach links
• Lies jedes Wort erst im Kopf, dann tippe auf „Aussprache zeigen“
• Gelernte Buchstaben kommen am Anfang der nächsten Einheit wieder

KEINE SERIEN
Jeder gelernte Buchstabe wird zu einer glasierten Kachel in deinem Innenhof. Ist eine Kachel zur Wiederholung fällig, verblasst sie ein wenig; zwei Minuten Nachglasieren bringen sie zurück. Lässt du einen Tag aus, geht nichts kaputt.

DEIN NAME AUF PERSISCH
Gib deinen Namen ein, sieh ihn in persischen Buchstaben und teile ihn als Karte.

KOSTENLOS STARTEN
Lektion 1 und 2 (8 Buchstaben, 20 Wörter) sind kostenlos. Pashmak Plus öffnet Lektion 3 bis 8: jährlich mit 7 Tagen kostenlosem Test, monatlich oder als einmaliger Kauf auf Lebenszeit. Abonnements verlängern sich automatisch, sofern sie nicht mindestens 24 Stunden vor Ende des laufenden Zeitraums gekündigt werden. Verwalten kannst du sie in den Einstellungen deiner Apple-ID.

DIE STIMMEN
Wörter, Sätze und alle 112 Lesetexte sprechen zwei KI-generierte persische Stimmen (neuronale Sprachsynthese), die Lesetexte in Schrift- und Umgangsform. Es sind keine Aufnahmen von Menschen. In den Hörübungen hörst du einzelne Wörter.

PRIVAT
Kein Konto, keine Werbung. Dein Fortschritt bleibt auf deinem iPhone.

Nutzungsbedingungen: https://keremsek99-wq.github.io/pashmak-ios/terms
Datenschutz: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## Turkish · `tr`

**Name (22/30)**  
`Pashmak · Farsça Öğren`  
App Store Connect refused `Pashmak: Farsça Öğren` on 25.12.2026 (name already in use), so the Turkish name stays as in 1.1.0.

**Subtitle (28/30)**  
`Fars alfabesi, okuma, kelime`

**Promotional text (142/170)**  
İlk Farsça kelimeni bir dakikada oku. Sonra 32 harfin hepsini, karo karo birleştirerek; yazı ve konuşma Farsçası yan yana. Bozulacak seri yok.

**Keywords (93/100)**  
`farsi,alfabe,harfler,yazma,kelimeler,iran,dil,başlangıç,nevruz,tahran,ders,sözlük,farsca,kurs`

**Description (2069/4000)**

```
Farsça, biri nerede koptuğunu gösterene kadar kesintisiz tek bir çizgi gibi görünür. بابا iki harf çiftinden oluşur ve onu ilk dakikanda okuyabilirsin.

Pashmak sana Farsça okumayı sıfırdan, üç ila beş dakikalık oturumlarla öğretir.

NE ÖĞRENİRSİN
• 32 harfin hepsini, en çok gerçek kelimeyi en önce açan sırayla. 2. ünitenin sonunda en sık kullanılan 20.000 Farsça kelimeden 853'ünü okuyabilirsin.
• Her harfi biçimleriyle (tek, başta, ortada, sonda) ve soluna hiç bağlanmayan sekiz harfi
• Aile, seyahat, aşk ve şiir üzerine 91 günlük kelime; Türkçeyle ortak olanlar (kitap, dost, pazar, çay) ayrıca gösterilir
• Yazı ve konuşma Farsçası yan yana: kitaplar خانه yazar, Tahran خونه der
• Sekiz gerçek cümle, her ünitenin sonunda bir tane; sonuncusu Sadi'den bir dize

BİR OTURUM NASIL GEÇER
• İki harfle ve biçimleriyle tanış
• Onları benzerlerinin arasında bul: ب پ ت ث yalnızca noktalarıyla ayrılır
• Kelimeleri karo karo, sağdan sola kur
• Her kelimeyi önce içinden oku, sonra Okunuşu göster'e dokun
• Öğrendiğin harfler bir sonraki oturumun başında geri gelir

SERİ YOK
Öğrendiğin her harf avlunda sırlı bir karoya dönüşür. Tekrar zamanı gelen karo biraz solar; iki dakikalık tekrar onu yeniden parlatır. Bir gün kaçırırsan hiçbir şey bozulmaz.

ADIN FARSÇA
Adını yaz, Farsça harflerle gör ve kart olarak paylaş.

ÜCRETSİZ BAŞLA
1. ve 2. üniteler (8 harf, 20 kelime) ücretsiz. Pashmak Plus 3–8. üniteleri açar: 7 gün ücretsiz denemeli yıllık, aylık ya da tek seferlik ömür boyu. Abonelikler, mevcut dönemin bitiminden en az 24 saat önce iptal edilmezse otomatik yenilenir. Apple Kimliği ayarlarından yönetebilirsin.

SESLER
Kelimeleri, cümleleri ve 112 okuma metninin hepsini yapay zekâyla üretilen iki Farsça ses okur (nöral metin okuma); okumaları hem yazı hem konuşma diliyle. Bunlar insan kaydı değildir. Dinleme alıştırmalarında tek tek kelimeler duyarsın.

GİZLİ
Hesap yok, reklam yok. İlerlemen iPhone'unda kalır.

Kullanım Koşulları: https://keremsek99-wq.github.io/pashmak-ios/terms
Gizlilik Politikası: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## Russian · `ru`

**Name (30/30)**  
`Pashmak: Персидский язык фарси`

**Subtitle (29/30)**  
`Алфавит, чтение, первые слова`

**Promotional text (148/170)**  
Прочитайте первое персидское слово за минуту. Затем все 32 буквы, соединяя их плитка за плиткой, с письменной и разговорной формой рядом. Без серий.

**Keywords (94/100)**  
`учить,изучение,буквы,письмо,иран,тегеран,новруз,уроки,для начинающих,словарь,письменность,курс`

**Description (2252/4000)**

```
Персидский текст кажется одной сплошной линией, пока кто-нибудь не покажет, где она прерывается. بابا — это две пары букв, и вы прочитаете это слово в первую же минуту.

Pashmak учит читать по-персидски (фарси) с нуля, занятиями по три–пять минут.

ЧТО ВЫ ИЗУЧИТЕ
• Все 32 буквы в порядке, который быстрее всего открывает настоящие слова. После второго раздела вы сможете прочитать 853 из 20 000 самых частотных персидских слов.
• Каждую букву во всех формах (отдельно, в начале, в середине, в конце) и восемь букв, которые никогда не соединяются с буквой слева
• 91 слово на каждый день: семья, путешествия, любовь и поэзия
• Письменный и разговорный персидский рядом: в книгах пишут خانه, в Тегеране говорят خونه
• Восемь настоящих фраз, по одной в конце каждого раздела, последняя — строка Саади

КАК ПРОХОДИТ ЗАНЯТИЕ
• Познакомьтесь с двумя буквами и их формами
• Найдите их среди похожих: ب پ ت ث различаются только точками
• Собирайте слова плитка за плиткой, справа налево
• Сначала прочитайте слово про себя, затем нажмите «Показать звучание»
• Выученные буквы возвращаются в начале следующего занятия

БЕЗ СЕРИЙ
Каждая выученная буква становится глазурованной плиткой в вашем дворике. Когда плитку пора повторить, она немного тускнеет, а две минуты повторения возвращают ей блеск. Пропустили день — ничего не сломалось.

ВАШЕ ИМЯ ПО-ПЕРСИДСКИ
Введите имя, посмотрите, как оно пишется персидскими буквами, и поделитесь открыткой.

НАЧНИТЕ БЕСПЛАТНО
Разделы 1 и 2 (8 букв, 20 слов) бесплатны. Pashmak Plus открывает разделы 3–8: годовая подписка с 7-дневным бесплатным периодом, месячная подписка или разовая покупка навсегда. Подписка продлевается автоматически, если её не отменить не позднее чем за 24 часа до конца текущего периода. Управлять подписками можно в настройках Apple ID.

ГОЛОСА
Слова, фразы и все 112 текстов озвучены двумя синтезированными персидскими голосами (нейронный синтез речи), тексты — в письменной и разговорной форме. Это не записи людей. В упражнениях на слух звучат отдельные слова.

КОНФИДЕНЦИАЛЬНОСТЬ
Без аккаунта и рекламы. Ваш прогресс хранится на iPhone.

Условия использования: https://keremsek99-wq.github.io/pashmak-ios/terms
Политика конфиденциальности: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## Spanish (Spain) · `es-ES`

**Name (30/30)**  
`Pashmak: Aprende persa y farsi`

**Subtitle (28/30)**  
`Alfabeto, lectura y palabras`

**Promotional text (161/170)**  
Lee tu primera palabra persa en un minuto. Después las 32 letras, unidas azulejo a azulejo, con el persa escrito y el hablado lado a lado. Sin rachas que romper.

**Keywords (99/100)**  
`letras,iran,idioma,leer,aprender,principiantes,escritura,vocabulario,nowruz,teherán,curso,lecciones`

**Description (2225/4000)**

```
El persa parece una sola línea continua hasta que alguien te enseña dónde se corta. بابا son dos pares de letras, y puedes leerla en tu primer minuto.

Pashmak te enseña a leer persa (farsi) desde cero, en sesiones de tres a cinco minutos.

QUÉ APRENDES
• Las 32 letras, en el orden que abre antes más palabras reales. Al terminar la unidad 2 puedes leer 853 de las 20.000 palabras persas más frecuentes.
• Cada letra en sus formas (aislada, inicial, media, final) y las ocho letras que nunca se unen por la izquierda
• 91 palabras cotidianas de familia, viajes, amor y poesía
• Persa escrito y hablado lado a lado: los libros escriben خانه, en Teherán se dice خونه
• Ocho frases reales, una al final de cada unidad; la última, un verso de Saadi

CÓMO ES UNA SESIÓN
• Conoce dos letras y sus formas
• Encuéntralas entre otras parecidas: ب پ ت ث solo se distinguen por sus puntos
• Construye palabras azulejo a azulejo, de derecha a izquierda
• Lee cada palabra primero en tu cabeza y luego toca «Mostrar sonido»
• Las letras que aprendiste vuelven al comienzo de la siguiente sesión

SIN RACHAS
Cada letra que aprendes se convierte en un azulejo esmaltado de tu patio. Cuando a un azulejo le toca repaso, pierde un poco de brillo, y dos minutos de reesmaltado lo recuperan. Si te saltas un día, no se rompe nada.

TU NOMBRE EN PERSA
Escribe tu nombre, míralo en letras persas y compártelo como tarjeta.

EMPIEZA GRATIS
Las unidades 1 y 2 (8 letras, 20 palabras) son gratis. Pashmak Plus abre las unidades 3 a 8: anual con 7 días de prueba gratis, mensual o una compra única para siempre. Las suscripciones se renuevan automáticamente salvo que se cancelen al menos 24 horas antes del final del periodo en curso. Puedes gestionarlas en los ajustes de tu ID de Apple.

LAS VOCES
Las palabras, las frases y las 112 lecturas las leen dos voces persas generadas por IA (síntesis de voz neuronal); las lecturas, en forma escrita y hablada. No son grabaciones de personas. La práctica de escucha usa palabras sueltas.

PRIVADO
Sin cuenta y sin anuncios. Tu progreso se queda en tu iPhone.

Términos de uso: https://keremsek99-wq.github.io/pashmak-ios/terms
Política de privacidad: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## Spanish (Mexico) · `es-MX`

**Name (30/30)**  
`Pashmak: Aprende persa y farsi`

**Subtitle (28/30)**  
`Alfabeto, lectura y palabras`

**Promotional text (161/170)**  
Lee tu primera palabra persa en un minuto. Después las 32 letras, unidas azulejo a azulejo, con el persa escrito y el hablado lado a lado. Sin rachas que romper.

**Keywords (98/100)**  
`learn,persian,alphabet,language,read,letters,iran,iranian,idioma,aprender,letras,curso,vocabulario`

**Description (2225/4000)**

```
El persa parece una sola línea continua hasta que alguien te enseña dónde se corta. بابا son dos pares de letras, y puedes leerla en tu primer minuto.

Pashmak te enseña a leer persa (farsi) desde cero, en sesiones de tres a cinco minutos.

QUÉ APRENDES
• Las 32 letras, en el orden que abre antes más palabras reales. Al terminar la unidad 2 puedes leer 853 de las 20,000 palabras persas más frecuentes.
• Cada letra en sus formas (aislada, inicial, media, final) y las ocho letras que nunca se unen por la izquierda
• 91 palabras cotidianas de familia, viajes, amor y poesía
• Persa escrito y hablado lado a lado: los libros escriben خانه, en Teherán se dice خونه
• Ocho frases reales, una al final de cada unidad; la última, un verso de Saadi

CÓMO ES UNA SESIÓN
• Conoce dos letras y sus formas
• Encuéntralas entre otras parecidas: ب پ ت ث solo se distinguen por sus puntos
• Construye palabras azulejo a azulejo, de derecha a izquierda
• Lee cada palabra primero en tu cabeza y luego toca «Mostrar sonido»
• Las letras que aprendiste vuelven al comienzo de la siguiente sesión

SIN RACHAS
Cada letra que aprendes se convierte en un azulejo esmaltado de tu patio. Cuando a un azulejo le toca repaso, pierde un poco de brillo, y dos minutos de reesmaltado lo recuperan. Si te saltas un día, no se rompe nada.

TU NOMBRE EN PERSA
Escribe tu nombre, míralo en letras persas y compártelo como tarjeta.

EMPIEZA GRATIS
Las unidades 1 y 2 (8 letras, 20 palabras) son gratis. Pashmak Plus abre las unidades 3 a 8: anual con 7 días de prueba gratis, mensual o una compra única para siempre. Las suscripciones se renuevan automáticamente salvo que se cancelen al menos 24 horas antes del final del periodo en curso. Puedes gestionarlas en los ajustes de tu ID de Apple.

LAS VOCES
Las palabras, las frases y las 112 lecturas las leen dos voces persas generadas por IA (síntesis de voz neuronal); las lecturas, en forma escrita y hablada. No son grabaciones de personas. La práctica de escucha usa palabras sueltas.

PRIVADO
Sin cuenta y sin anuncios. Tu progreso se queda en tu iPhone.

Términos de uso: https://keremsek99-wq.github.io/pashmak-ios/terms
Política de privacidad: https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## French · `fr-FR`

**Name (28/30)**  
`Pashmak: Apprendre le persan`

**Subtitle (27/30)**  
`Farsi : alphabet et lecture`

**Promotional text (159/170)**  
Lis ton premier mot persan en une minute. Puis les 32 lettres, assemblées carreau par carreau, avec le persan écrit et parlé côte à côte. Aucune série à tenir.

**Keywords (94/100)**  
`lettres,iran,langue,lire,débutant,mots,écriture,vocabulaire,norouz,nowruz,téhéran,cours,leçons`

**Description (2393/4000)**

```
Le persan ressemble à une seule ligne continue jusqu'à ce que quelqu'un te montre où elle se coupe. بابا, ce sont deux paires de lettres, et tu peux le lire dès ta première minute.

Pashmak t'apprend à lire le persan (farsi) à partir de zéro, en séances de trois à cinq minutes.

CE QUE TU APPRENDS
• Les 32 lettres, dans l'ordre qui ouvre le plus vite de vrais mots. À la fin de l'unité 2, tu peux lire 853 des 20 000 mots persans les plus fréquents.
• Chaque lettre sous ses formes (isolée, initiale, médiane, finale) et les huit lettres qui ne se lient jamais à gauche
• 91 mots du quotidien sur la famille, le voyage, l'amour et la poésie
• Le persan écrit et parlé côte à côte : les livres écrivent خانه, à Téhéran on dit خونه
• Huit vraies phrases, une à la fin de chaque unité ; la dernière est un vers de Saadi

COMMENT SE PASSE UNE SÉANCE
• Découvre deux lettres et leurs formes
• Retrouve-les parmi des lettres qui leur ressemblent : ب پ ت ث ne diffèrent que par leurs points
• Construis des mots carreau par carreau, de droite à gauche
• Lis chaque mot d'abord dans ta tête, puis touche « Afficher le son »
• Les lettres apprises reviennent au début de la séance suivante

AUCUNE SÉRIE
Chaque lettre apprise devient un carreau émaillé dans ta cour. Quand un carreau doit être révisé, il pâlit un peu, et deux minutes pour le réémailler lui rendent son éclat. Si tu sautes un jour, rien ne se casse.

TON PRÉNOM EN PERSAN
Tape ton prénom, vois-le en lettres persanes et partage-le sous forme de carte.

COMMENCE GRATUITEMENT
Les unités 1 et 2 (8 lettres, 20 mots) sont gratuites. Pashmak Plus ouvre les unités 3 à 8 : abonnement annuel avec 7 jours d'essai gratuit, mensuel ou achat unique à vie. Les abonnements se renouvellent automatiquement sauf annulation au moins 24 heures avant la fin de la période en cours. Tu peux les gérer dans les réglages de ton identifiant Apple.

LES VOIX
Les mots, les phrases et les 112 lectures sont lus par deux voix persanes générées par IA (synthèse vocale neuronale), les lectures à l’écrit et à l’oral. Ce ne sont pas des enregistrements de personnes. L’entraînement à l’écoute porte sur des mots isolés.

PRIVÉ
Pas de compte, pas de publicité. Ta progression reste sur ton iPhone.

Conditions d'utilisation : https://keremsek99-wq.github.io/pashmak-ios/terms
Politique de confidentialité : https://keremsek99-wq.github.io/pashmak-ios/privacy
```

## Notes

- Every description says the voices are AI-generated. From 1.2.0 the voices paragraph says all 112 readings are voiced (450 clips merged from audio/readings-1-1-201); the 1.1.0 text in App Store Connect still says the readings are text only, which is right for 1.1.0. From 1.2.0 the app sends anonymous funnel counts (no identifier); the privacy policy says so and the App Privacy label already declares Product Interaction (not linked, analytics). No description needs to change: progress still stays on the iPhone.
- What's New texts: `AppStore/whats-new.json` (1.1.0 as submitted, 1.2.0 draft).
- From 1.2.0 the interface and course text are in all six languages the listing uses (en, tr, de, ru, es, fr; `es-MX` uses the Spanish one), so no description mentions an English interface. Until 1.2.0 is live, the German and Russian listings should keep the "interface is English" line, and Spanish and French should not go live.
- Words already in the name or subtitle are not repeated in keywords; Apple indexes them from there.
- Names changed 25.12.2026 for 1.2.0: the old `Pashmak · Persian & Farsi` had no "Learn" and the old subtitle no "alphabet"; the app was not in the first App Store web results (US) for "learn persian" or "farsi alphabet". Do not change name, subtitle, keywords or screenshots again for 14 days after 1.2.0 goes live, so the effect can be read.
- `es-MX` is there for Mexico and Latin America, and because the US store also shows Spanish (Mexico), which it does not do for `es-ES`. Its keywords mix Spanish and English for that reason. Use the `es` screenshot set.
- Not used anywhere: competitor names, the studio's other apps, "native speaker" or "recorded" claims, "Ottoman".
