# In-App Event: Nowruz 2027 (draft)

Nothing here is created or submitted in App Store Connect. Creating and submitting the event needs Kerem's explicit approval.

## Dates

- Equinox: 20 March 2027, 20:24 UTC. In Tehran (UTC+3:30) that is 23:54, after noon, so Nowruz (1 Farvardin 1406) is **21 March 2027** in Iran.
- Event: **14 March 2027 00:00 → 3 April 2027 23:59** (local time of each storefront), 21 days; Sizdah Bedar, the 13th day, is 2 April. The limit is 31 days.
- Publish on the App Store: **28 February 2027**, the earliest allowed (14 days before the start).
- In the app the Nowruz card is on Home from 7 March to 3 April every year; pashmak://nowruz opens the page at any time.

## Settings in App Store Connect

- Reference name: Nowruz 2027
- Badge: Special Event
- Purpose: Appropriate for all users
- Priority: Normal
- Deep link: `pashmak://nowruz`
- In-app purchase required: No (the page is free)
- Regions: all
- Media: `nowruz-card-1920x1080.png` (event card) and `nowruz-details-1080x1920.png` (details page; the bottom ~510 px is blurred by the App Store, so it is kept empty). Regenerate with `python3 AppStore/event/generate.py`.

## Text

| Locale | Event name (30) | Short description (50) | Long description (120) |
|---|---|---|---|
| en-US | Nowruz: Read the Haft-sin (25) | Seven Persian words for the new year, all with س (48) | Learn the letter س and read the seven things on the Nowruz table. Free for everyone, with a greeting card to send. (114) |
| de-DE | Nowruz: Haft-sin lesen (22) | Sieben persische Wörter zum Neujahr, alle mit س (47) | Lerne den Buchstaben س und lies die sieben Dinge auf dem Nowruz-Tisch. Kostenlos für alle, mit Grußkarte. (105) |
| tr | Nevruz: Heft-sin'i oku (22) | Yeni yıl için yedi Farsça kelime, hepsi س ile (45) | س harfini öğren, Nevruz sofrasındaki yedi şeyi oku. Herkese ücretsiz; gönderebileceğin bir tebrik kartıyla. (107) |
| ru | Новруз: читаем хафт-син (23) | Семь персидских слов к Новому году, все на س (44) | Выучите букву س и прочитайте семь предметов праздничного стола Новруза. Бесплатно для всех, с открыткой. (104) |

## What the event opens

A free page in the app: the letter س, the seven things of the Haft-sin table (سبزه sprouts, سمنو samanu, سنجد oleaster, سیر garlic, سیب apple, سماق sumac, سرکه vinegar) with what each stands for, the greetings نوروز مبارک and سال نو مبارک, and a greeting card to share (with the learner's name in Persian if they made a name card). From 1.2.0 the app's own counts do not include a Nowruz page view; read the event in App Store Connect (In-App Events analytics).

## Timeline risk

- An In-App Event is only shown for an app that is live on the App Store. The portfolio gate (28.02.2027) is "MVP submitted"; if the app goes live after 28 February, the event shows for fewer than 14 days before it starts.
- Recommended: submit 1.0 by **10 February 2027**, the event by **20 February 2027**. Both dates need operation approval from Kerem.
- Native review of the seven words and their meanings is part of the general content review before release.
