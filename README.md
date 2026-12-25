# Pashmak — learn to read Persian

iOS app (SwiftUI, iOS 17+) that teaches the Persian script: 32 letters in a data-driven order, how they join,
and everyday words in their written and spoken (Tehran) forms. Brand: Kāshi (glazed tiles), mascot Pashmak the Persian cat.

## Layout

- `PashmakKit/` — Swift package with everything that is not UI, tested with `swift test --package-path PashmakKit`:
  the alphabet and joining rules (`Script`), the 8-unit course with words, spoken forms and closing lines (`Curriculum`),
  pronunciations (`Pronunciation`), spaced review 1-3-7-16-35 days (`Review`), saved progress and free/paid access
  (`Progress`), and name spelling for the share card (`NameSpelling`).
- `Pashmak/` — the app: `Design/` (palette, type, tiles, mascot), `Services/` (StoreKit 2, audio clips, reminders,
  funnel counts), `Features/` (onboarding, session steps, courtyard, paywall, name card, settings).
- `project.yml` — XcodeGen spec. The Xcode project is generated, not committed.

## Build

```
brew install xcodegen
xcodegen generate
open Pashmak.xcodeproj
```

The scheme runs with `Pashmak/Pashmak.storekit`, so purchases work in the simulator without App Store Connect.

## CI

- `CI` (every pull request and push to `main`): PashmakKit tests and an unsigned Release build.
- `TestFlight` (push to `main`): signed archive and upload. Needs the secrets below.
- `Audio` (by hand): generates the voice clips with Azure and pushes them to `audio/generated`.

## One-time setup

1. App ID `com.keremsekerci.pashmak`, then an app record named **Pashmak: Learn Persian & Farsi**
   (subtitle **Alphabet, reading, first words**), primary category Education.
2. Subscription group **Pashmak Plus** with `com.keremsekerci.pashmak.yearly` (1 year, 7-day free introductory offer)
   and `com.keremsekerci.pashmak.monthly` (1 month). Non-consumable `com.keremsekerci.pashmak.lifetime`.
   Working prices (Varsayım, to be confirmed): 39.99 USD/year, 7.99 USD/month, 69.99 USD lifetime. Family Sharing on.
3. Repository secrets for TestFlight: `IOS_DIST_P12_BASE64`, `IOS_DIST_P12_PASSWORD`, `ASC_KEY_ID`, `ASC_ISSUER_ID`,
   `ASC_KEY_P8_BASE64`, `APPLE_TEAM_ID`, `ASC_APP_ID`. The provisioning profile is created by `scripts/asc_signing.py`.
4. Repository secrets for audio: `AZURE_SPEECH_KEY`, `AZURE_SPEECH_REGION`.
5. Funnel counts: anonymous counters sent to `PashmakFunnelEndpoint` in `Pashmak/Info.plist` (a Cloudflare Worker, see `telemetry-worker/README.md`). Empty turns sending off; DEBUG builds do not send.
6. GitHub Pages from `docs/` on `main`. Privacy URL `https://keremsek99-wq.github.io/pashmak-ios/privacy`,
   terms `…/terms`, support `…/`.
7. App Privacy in App Store Connect: Usage Data → Product Interaction, not linked to the user, not used for tracking,
   purpose Analytics. Nothing else is collected.

## Learning design

- Letter order comes from the wordfreq Persian list (top 20,000 words): after unit 2 a learner can read 853 of them,
  after unit 4 8,000. The counts are in `Curriculum.units` and in `studio-hq/ideas/farsca-curriculum.md`.
- Each unit has three sessions of 3–5 minutes: warm-up (due tiles), meet two letters, find them among look-alikes,
  build words, read words (silently first, then Show sound), and a real closing line at the end of the unit.
- No streak. A tile that comes due fades on the courtyard board; re-glazing takes about two minutes. At most one reminder a day.
- Units 1 and 2 are free; the paywall can always be closed.

## Known gaps in this first build

- Audio clips are not generated yet (needs the Azure secrets). Until then the play buttons are hidden.
- The voices are AI-generated (Azure fa-IR). Store text must not claim native or recorded voices.
- All Persian words, spoken forms, pronunciations and lines need a native Persian speaker's review before release.
- Interface languages: English and Turkish (from the device language). Store listing languages are a separate task.
