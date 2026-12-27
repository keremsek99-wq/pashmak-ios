# Pashmak funnel counts

Anonymous aggregate counters for the Pashmak iPhone app. Same design as the Kartuli (Kvi) worker, with its own D1 database. The worker adds up reports. It does not store a person, a device, or an IP address.

This folder is not deployed by CI. Deploy it yourself when you want the counts.

## What gets stored

One D1 row per combination of:

| Column | Meaning |
|---|---|
| `name` | Event name, from the allow-list below |
| `version` | App marketing version, such as `1.2.0` |
| `region` | Two-letter region code from the language settings, or `ZZ` |
| `lang` | UI language subtag, such as `en`. The app ships `en`, `tr`, `de`, `ru`, `es` and `fr` |
| `env` | `appstore`, `testflight`, or `debug` |
| `day` | UTC calendar day, `yyyy-MM-dd` |
| `lesson` | Session number (unit 1 session 1 is 1, unit 8 session 3 is 24) for `lesson_completed` and `lesson_step`, otherwise `0` |
| `source` | For `paywall_shown` and `paywall_closed`: `lesson` (a locked session), `reading` (a locked reading), `settings` or `onboarding`. For `notif_allowed` and `notif_denied`: `lesson` (the reminder offer after a session), `trial` (the start of the free week) or `settings`. For `lesson_step`: the step, such as `meet1`, `pick2`, `read3`, `review1`, `line` or `win`. For `onboarding_step`: `word`, `read` or `why`. For `buy_tapped`, `plan_selected`, `trial_started` and `purchase_success`: `yearly`, `monthly` or `lifetime`. Otherwise empty |
| `n` | How many reports fell in that bucket |

A report that does not match the allow-list is ignored. Fields other than the ones above are ignored, so a client bug cannot start storing an identifier.

The connecting IP is hashed and used only as an in-memory rate-limit key (120 requests a minute per address, per isolate). It is not written to D1 and not written to the worker log. The log line for a successful post is `{"msg":"ingest","accepted":N}`.

## Endpoints

`POST /e`

```json
{
  "events": [
    {
      "name": "lesson_completed",
      "version": "1.2.0",
      "region": "US",
      "lang": "en",
      "env": "appstore",
      "day": "2026-12-26",
      "lesson": 3
    }
  ]
}
```

At most 20 events, and at most 8 KB. `Content-Type` must be `application/json`. A well-formed batch returns `200` and `{"accepted": N}` where N is how many events were counted. Invalid events inside an otherwise well-formed batch are skipped. Malformed JSON returns `400`. A flood returns `429`.

`GET /summary`

Requires `Authorization: Bearer <SUMMARY_TOKEN>`. The token is a Worker secret. It is not in this repo.

```json
{ "funnel": [ { "name": "lesson_completed", "lesson": 1, "env": "appstore", "n": 40 } ] }
```

Query `env=appstore` to drop TestFlight and debug. Query `version=1.2.0` to one version. `detail=1` returns the separate region, language, version and day buckets (up to 2000 rows) instead of the rolled-up funnel.

`GET /health` returns `{"ok":true}` and no counts.

## Events

Same list as `FunnelEvent.allowedNames` in `PashmakKit/Sources/PashmakKit/Funnel.swift`:

- `first_launch`, `app_open`
- `onboarding_step` (requires `source`: `word` when the first word is shown, `read` when it is read, `why` when the reason question is shown)
- `onboarding_done`
- `lesson_step` (requires `lesson`, 1 through 6, and `source`: `meet`, `pick`, `build`, `read` or `review` followed by 1 to 9, or `line`, `message` or `win`)
- `lesson_completed` (requires `lesson`, 1 through 64)
- `free_limit_reached` (the first locked session or reading was tapped)
- `paywall_shown`, `paywall_closed` (require `source`: `lesson`, `reading`, `settings` or `onboarding`; closed means closed without buying)
- `plan_selected` (a plan picked other than the one already selected), `buy_tapped`, `trial_started`, `purchase_success` (require `source`: `yearly`, `monthly` or `lifetime`)
- `notif_allowed`, `notif_denied` (the answer to the system notification prompt; require `source`: `lesson`, `trial` or `settings`)
- `trial_renewal_off` (the app saw a free week with renewal off; requires `source`: `d0`–`d6`, the day of the week when the app saw it, not necessarily the day it was turned off)
- `cancel_reason` (the optional answer to why renewal was turned off; requires `source`: `price`, `time`, `fit`, `trying`, `later` or `skip`)
- `purchase_failed`, `purchase_cancelled`, `restore_tapped`, `restore_success`
- `reading_completed`, `reglaze_done`, `name_card_made`

On the phone, `first_launch`, `onboarding_done`, `free_limit_reached`, each `onboarding_step`, each session number and each `lesson_step` (per session and step) are queued once per install, and so are `paywall_shown` and `paywall_closed` per source, `plan_selected` per plan and `buy_tapped`. These count people, not openings. The system asks about notifications once per install, so `notif_allowed` / `notif_denied` come at most once too. `trial_renewal_off` and `cancel_reason` are kept once per install. `app_open` is queued once per UTC day. The others are queued every time. Erasing progress does not reset the once-per-install flags.

## Deploy

1. `cd telemetry-worker && npm ci`
2. `npx wrangler login` (the Cloudflare account that runs `kartuli-funnel`)
3. `database_id` in `wrangler.toml` is the deployed database `pashmak-funnel` (`1688182f-683d-4d57-9215-cb5404625e4d`). Create a new one with `npx wrangler d1 create pashmak-funnel` only if it is gone.
4. `npx wrangler d1 migrations apply pashmak-funnel --remote`
5. `npx wrangler deploy`
6. Choose a long random token and set it without writing it into the repo: `npx wrangler secret put SUMMARY_TOKEN`
7. `PashmakFunnelEndpoint` in `Pashmak/Info.plist` is `https://pashmak-funnel.ilmek-oyun.workers.dev/e`. It must stay `https`. Clear the key to turn sending off.
8. Read the App Store funnel:

   ```bash
   curl -sS -H "Authorization: Bearer $SUMMARY_TOKEN" \
     "https://pashmak-funnel.ilmek-oyun.workers.dev/summary?env=appstore"
   ```

Deploy before an app version that sends new events reaches users: the app does not resend events the worker refused.

Do not commit `.dev.vars` or the token. For a local worker:

```bash
echo 'SUMMARY_TOKEN=local-dev-only' > .dev.vars
npx wrangler d1 migrations apply pashmak-funnel --local
npx wrangler dev
```

`npm test` checks validation, the rate limit, and the token compare. `npm run check` regenerates `worker-configuration.d.ts` (gitignored) and type-checks the worker.

D1's free allocation covers this. Rows are counters, not one row per report.

## Limits

Anyone who can see the ingest URL can post counts. The app has to contain that URL, so the totals can be inflated. The rate limit only slows that down. There is no client secret: a secret shipped in the app is not a secret, and a per-install id is what this design does not collect. Read the numbers as a rough funnel, and keep `env=testflight` and `env=debug` out of the App Store total (`?env=appstore`).
