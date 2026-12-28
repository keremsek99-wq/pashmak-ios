import assert from "node:assert/strict";
import test from "node:test";
import { readLimited } from "../src/body.ts";
import { WindowLimiter } from "../src/limit.ts";
import { bearerToken, tokenMatches } from "../src/token.ts";
import { EVENT_NAMES, MAX_EVENTS, parseBatch } from "../src/validate.ts";

const base = {
  version: "1.2.0",
  region: "US",
  lang: "en",
  env: "appstore",
  day: "2026-12-26",
};

test("the allow-list is the twenty-four Pashmak events", () => {
  assert.deepEqual(EVENT_NAMES, [
    "first_launch",
    "app_open",
    "onboarding_step",
    "onboarding_done",
    "lesson_step",
    "lesson_completed",
    "free_limit_reached",
    "paywall_shown",
    "buy_tapped",
    "trial_started",
    "purchase_success",
    "purchase_failed",
    "purchase_cancelled",
    "restore_tapped",
    "restore_success",
    "reading_completed",
    "reglaze_done",
    "name_card_made",
    "paywall_closed",
    "plan_selected",
    "notif_allowed",
    "notif_denied",
    "trial_renewal_off",
    "cancel_reason",
  ]);
});

test("renewal off keeps the day it was seen and the reason keeps one of the fixed answers", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "trial_renewal_off", source: "d0" },
      { ...base, name: "cancel_reason", source: "later" },
      { ...base, name: "cancel_reason", source: "skip" },
      { ...base, name: "trial_renewal_off", source: "d7" },
      { ...base, name: "trial_renewal_off" },
      { ...base, name: "cancel_reason", source: "too pricey" },
      { ...base, name: "cancel_reason", source: "price", lesson: 3 },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events, [
    { ...base, name: "trial_renewal_off", lesson: 0, source: "d0" },
    { ...base, name: "cancel_reason", lesson: 0, source: "later" },
    { ...base, name: "cancel_reason", lesson: 0, source: "skip" },
  ]);
});

test("paywall closes keep their source, plan picks their plan, notification answers where they were asked", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "paywall_closed", source: "lesson" },
      { ...base, name: "plan_selected", source: "monthly" },
      { ...base, name: "notif_allowed", source: "lesson" },
      { ...base, name: "notif_denied", source: "trial" },
      { ...base, name: "notif_allowed", source: "settings" },
      { ...base, name: "paywall_closed", source: "trial" },
      { ...base, name: "paywall_closed" },
      { ...base, name: "plan_selected", source: "weekly" },
      { ...base, name: "notif_denied", source: "onboarding" },
      { ...base, name: "notif_allowed" },
      { ...base, name: "notif_allowed", source: "lesson", lesson: 1 },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events, [
    { ...base, name: "paywall_closed", lesson: 0, source: "lesson" },
    { ...base, name: "plan_selected", lesson: 0, source: "monthly" },
    { ...base, name: "notif_allowed", lesson: 0, source: "lesson" },
    { ...base, name: "notif_denied", lesson: 0, source: "trial" },
    { ...base, name: "notif_allowed", lesson: 0, source: "settings" },
  ]);
});

test("each event keeps only its own dimensions", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "lesson_completed", lesson: 3, deviceId: "nope", idfa: "nope" },
      { ...base, name: "paywall_shown", source: "lesson", user: "nope" },
      { ...base, name: "onboarding_step", source: "read" },
      { ...base, name: "buy_tapped", source: "yearly" },
      { ...base, name: "trial_started", source: "yearly" },
      { ...base, name: "purchase_success", source: "lifetime" },
      { ...base, name: "reading_completed" },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events, [
    { ...base, name: "lesson_completed", lesson: 3, source: "" },
    { ...base, name: "paywall_shown", lesson: 0, source: "lesson" },
    { ...base, name: "onboarding_step", lesson: 0, source: "read" },
    { ...base, name: "buy_tapped", lesson: 0, source: "yearly" },
    { ...base, name: "trial_started", lesson: 0, source: "yearly" },
    { ...base, name: "purchase_success", lesson: 0, source: "lifetime" },
    { ...base, name: "reading_completed", lesson: 0, source: "" },
  ]);
  assert.equal(JSON.stringify(parsed.events).includes("deviceId"), false);
  assert.equal(JSON.stringify(parsed.events).includes("idfa"), false);
});

test("steps of the six free sessions keep their session and step", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "lesson_step", lesson: 1, source: "meet1" },
      { ...base, name: "lesson_step", lesson: 1, source: "review2" },
      { ...base, name: "lesson_step", lesson: 3, source: "line" },
      { ...base, name: "lesson_step", lesson: 6, source: "win" },
      { ...base, name: "lesson_step", lesson: 7, source: "meet1" },
      { ...base, name: "lesson_step", lesson: 1, source: "meet10" },
      { ...base, name: "lesson_step", lesson: 1, source: "find1" },
      { ...base, name: "lesson_step", lesson: 1 },
      { ...base, name: "lesson_step", source: "win" },
      { ...base, name: "paywall_shown", source: "meet1" },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events, [
    { ...base, name: "lesson_step", lesson: 1, source: "meet1" },
    { ...base, name: "lesson_step", lesson: 1, source: "review2" },
    { ...base, name: "lesson_step", lesson: 3, source: "line" },
    { ...base, name: "lesson_step", lesson: 6, source: "win" },
  ]);
});

test("invalid events are skipped and a broken batch is refused", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "screen_view" },
      { ...base, name: "lesson_completed", lesson: 0 },
      { ...base, name: "lesson_completed", lesson: 65 },
      { ...base, name: "lesson_completed", lesson: 1.5 },
      { ...base, name: "lesson_completed", lesson: 2, source: "lesson" },
      { ...base, name: "paywall_shown", source: "email" },
      { ...base, name: "paywall_shown", source: "settings", lesson: 4 },
      { ...base, name: "onboarding_step", source: "name" },
      { ...base, name: "buy_tapped" },
      { ...base, name: "buy_tapped", source: "weekly" },
      { ...base, name: "trial_started", source: "yearly", lesson: 1 },
      { ...base, name: "reglaze_done", source: "yearly" },
      { ...base, name: "app_open", env: "sandbox" },
      { ...base, name: "app_open", region: "USA" },
      { ...base, name: "app_open", lang: "english" },
      { ...base, name: "app_open", day: "2026-02-31" },
      { ...base, name: "app_open", version: "1.2.0 (1)" },
      { ...base, name: "free_limit_reached" },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events.map((event) => event.name), ["free_limit_reached"]);

  assert.deepEqual(parseBatch(null), { ok: false });
  assert.deepEqual(parseBatch({ events: "nope" }), { ok: false });
  assert.equal(parseBatch({ events: Array.from({ length: MAX_EVENTS + 1 }, () => ({ ...base, name: "app_open" })) }).ok, false);
  const empty = parseBatch({ events: [] });
  assert.equal(empty.ok, true);
  if (empty.ok) assert.deepEqual(empty.events, []);
});

test("testflight and debug are accepted and can be filtered later by env", () => {
  const parsed = parseBatch({
    events: [
      { ...base, name: "first_launch", env: "testflight" },
      { ...base, name: "first_launch", env: "debug" },
    ],
  });
  assert.equal(parsed.ok, true);
  if (!parsed.ok) return;
  assert.deepEqual(parsed.events.map((event) => event.env), ["testflight", "debug"]);
});

test("the rate limit is per key and resets with the window", () => {
  const limiter = new WindowLimiter(2, 1000);
  assert.equal(limiter.allow("a", 0), true);
  assert.equal(limiter.allow("a", 10), true);
  assert.equal(limiter.allow("a", 20), false);
  assert.equal(limiter.allow("b", 20), true);
  assert.equal(limiter.allow("a", 1000), true);
});

test("the bearer token matches without accepting a prefix or an empty secret", async () => {
  assert.equal(bearerToken("Bearer secret-value"), "secret-value");
  assert.equal(bearerToken("Basic secret-value"), null);
  assert.equal(bearerToken(null), null);
  assert.equal(await tokenMatches("secret-value", "secret-value"), true);
  assert.equal(await tokenMatches("secret-value", "secret-other"), false);
  assert.equal(await tokenMatches("secret", ""), false);
  assert.equal(await tokenMatches("", "secret"), false);
  assert.equal(await tokenMatches("secret-value-long", "secret"), false);
});

test("a body over the cap is refused and a small one is kept", async () => {
  const small = new Blob(["{\"events\":[]}"]).stream();
  const kept = await readLimited(small, 100);
  assert.equal(new TextDecoder().decode(kept ?? new Uint8Array()), "{\"events\":[]}");

  const big = new Blob([new Uint8Array(50)]).stream();
  assert.equal(await readLimited(big, 20), null);
});
