# Release checklist: Pashmak 1.0.0

From `studio-hq/playbooks/release-checklist.md`, filled on 10.12.2026. Submission to App Review needs Kerem's explicit approval.

Legend: [x] done · [ ] open (owner in brackets)

## App Store Connect state (10.12.2026)

App record: Apple ID 6845438398, SKU `pashmak-ios-1`, bundle `com.keremsekerci.pashmak`.

- [x] App Information in en-US, de-DE, tr, ru: name, subtitle, categories Education / Reference, content rights, age rating 4+.
- [x] Pricing: free; available in 174 of 175 storefronts (China mainland off).
- [x] App Privacy published: Product Interaction, not linked, no tracking; privacy URL set for all four languages.
- [x] Subscription group Pashmak Plus with display names in four languages; yearly (level 1, 39.99 USD, 7-day free trial) and monthly (level 2, 7.99 USD), each with four localizations.
- [x] Lifetime non-consumable (Apple ID 6845448837), 69.99 USD, four localizations.
- [x] Review screenshot (paywall with prices) on yearly, monthly and lifetime. Yearly introductory offer confirmed: free for the first week, from 10.12.2026, no end date.
- [x] Version 1.0: promotional text, description, keywords, support URL in four languages; copyright; 7 screenshots per language in the 6.3" slot; review notes; sign-in not required; automatic release after approval.
- [ ] App Review contact: first name, last name, phone, email (Kerem).
- [ ] Build selected (needs the TestFlight secrets and a green TestFlight run).
- [ ] Products attached to the version, then Add for Review → Submit.

## Product

- [x] Analytics SDK in place with the core events: `first_word_read`, `paywall_view`, `trial_start` / `purchase`, `session_complete`, `unit_complete`, `reglaze_done`, `name_card_made`, `nowruz_view`. Day-1/day-7 return comes from TelemetryDeck's own session signals.
- [ ] TelemetryDeck app ID set in `project.yml` (Kerem). Until then analytics stay off.
- [x] Paywall shows price, period and renewal terms above the button; Restore Purchases on the paywall and in Settings; Terms and Privacy linked.
- [x] No account, so no in-app account deletion is needed.
- [ ] Offline and error states tested on a device: products not loading (message and Try again exist), purchase pending, purchase failed (Kerem, TestFlight).
- [ ] Kerem's device test on TestFlight (needs App ID, products and TestFlight secrets).
- [ ] Voice clips generated and bundled (needs `AZURE_SPEECH_KEY` / `AZURE_SPEECH_REGION`), then a listening pass.
- [ ] Native Persian review of words, spoken forms, pronunciations, sentences, Nowruz page and clips (budget approval: Kerem).

## App Review risk

- [x] No medical, health or financial claims.
- [x] No third-party brands or logos in the app or store text (checked by `scripts/check_listing.py`).
- [x] Store text tells the truth about the voices: "AI-generated", "not recordings of people", in all four languages and in Settings.
- [x] Privacy label matches the code: Product Interaction, not linked, no tracking (`Pashmak/PrivacyInfo.xcprivacy`).
- [x] No ad SDK, so no ATT prompt.
- [x] Terms and Privacy links live: GitHub Pages from `docs/` on `main` switched on 10.12.2026; support, privacy and terms URLs open.
- [ ] Support page contact: today only GitHub issues (needs a GitHub account). Add an e-mail address before submission to avoid a Guideline 1.5 note (Kerem picks the address).
- [x] Guideline 4.3: differences from Kartuli and Siang written into `AppStore/review-notes.md`.

## Store page

- [x] Name and subtitle keyword-led in four languages (`AppStore/listing.json`); App Store name clash checked in G0, trademark pre-search in portfolio (legal approval needed before any filing).
- [x] Screenshots from the current build: generated from the simulator (`AppStore/screenshots/`), uploaded in the 6.3" slot via `AppStore/screenshots/resize_63.py`. Regenerate if content changes before submission.
- [x] Localizations: en-US, de-DE, tr, ru.
- [ ] Country prices decided (Kerem). Working prices are a Varsayım: 39.99 USD/year, 7.99 USD/month, 69.99 USD lifetime.

## Account and revenue

- [ ] Revenue goes to the studio's developer account and bank account, not Şirvanlı's (Kerem confirms in Agreements, Tax and Banking).
- [x] Bundle ID `com.keremsekerci.pashmak`. SKU: suggest `pashmak-ios-1`; write it into `portfolio.yaml` when the app record is created.

## Nowruz In-App Event

- [x] In-app page and deep link `pashmak://nowruz` built.
- [x] Event text in four languages and media drafted (`AppStore/in-app-event-nowruz.md`, `AppStore/event/`).
- [ ] App live before 28.02.2027 so the event can be published 14 days ahead (recommended submission 10.02.2027).
