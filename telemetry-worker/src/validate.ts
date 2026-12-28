/** Keep in step with FunnelEvent.allowedNames in PashmakKit/Sources/PashmakKit/Funnel.swift. */
export const EVENT_NAMES = [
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
] as const;

/** Where a paywall was opened from (paywall_shown, paywall_closed). */
export const SOURCES = ["lesson", "reading", "settings", "onboarding"] as const;
/** The first-run screens: the first word shown, the first word read, the reason question. */
export const ONBOARDING_STEPS = ["word", "read", "why"] as const;
/** The plan on buy_tapped, plan_selected, trial_started and purchase_success. */
export const PLANS = ["yearly", "monthly", "lifetime"] as const;
/** Where the system notification prompt was asked (notif_allowed, notif_denied). */
export const NOTIF_SOURCES = ["lesson", "trial", "settings"] as const;
/** The free-week day the app saw renewal off (trial_renewal_off). */
export const RENEWAL_DAYS = ["d0", "d1", "d2", "d3", "d4", "d5", "d6"] as const;
/** The fixed answers to why renewal was turned off (cancel_reason). */
export const CANCEL_REASONS = ["price", "time", "fit", "trying", "later", "skip"] as const;
/** Keep in step with FunnelStep in Funnel.swift: a step kind with its round, or a step a session has once. */
export const STEP = /^(?:(?:meet|pick|build|read|review)[1-9]|line|message|win)$/;
/** lesson_step is sent for the free sessions only (units 1 and 2, three sessions each). */
export const STEP_LESSON_MAX = 6;
export const ENVS = ["appstore", "testflight", "debug"] as const;

export const MAX_EVENTS = 20;
export const MAX_BODY_BYTES = 8192;
export const LESSON_MIN = 1;
export const LESSON_MAX = 64;

const NAMES = new Set<string>(EVENT_NAMES);
const SOURCE_SET = new Set<string>(SOURCES);
const ONBOARDING_SET = new Set<string>(ONBOARDING_STEPS);
const PLAN_SET = new Set<string>(PLANS);
const PLAN_EVENTS = new Set<string>(["buy_tapped", "plan_selected", "trial_started", "purchase_success"]);
const NOTIF_SET = new Set<string>(NOTIF_SOURCES);
const NOTIF_EVENTS = new Set<string>(["notif_allowed", "notif_denied"]);
const RENEWAL_SET = new Set<string>(RENEWAL_DAYS);
const REASON_SET = new Set<string>(CANCEL_REASONS);
const ENV_SET = new Set<string>(ENVS);
const VERSION = /^[0-9A-Za-z._-]{1,20}$/;
const REGION = /^[A-Z]{2}$/;
const LANG = /^[a-z]{2,3}$/;

export type IngestEvent = {
  name: string;
  version: string;
  region: string;
  lang: string;
  env: string;
  day: string;
  /** 0 when this event has no session number. */
  lesson: number;
  /** Empty when this event has no source; a paywall source, a step, an onboarding screen or a plan. */
  source: string;
};

export type ParseResult = { ok: true; events: IngestEvent[] } | { ok: false };

export function parseBatch(value: unknown): ParseResult {
  if (!isRecord(value) || !Array.isArray(value.events) || value.events.length > MAX_EVENTS) {
    return { ok: false };
  }
  const events: IngestEvent[] = [];
  for (const item of value.events) {
    const parsed = parseEvent(item);
    if (parsed) events.push(parsed);
  }
  return { ok: true, events };
}

export function validEnv(value: string): boolean {
  return ENV_SET.has(value);
}

export function validVersion(value: string): boolean {
  return VERSION.test(value);
}

function parseEvent(value: unknown): IngestEvent | null {
  if (!isRecord(value)) return null;
  const name = value.name;
  const version = value.version;
  const region = value.region;
  const lang = value.lang;
  const env = value.env;
  const day = value.day;
  if (typeof name !== "string" || !NAMES.has(name)) return null;
  if (typeof version !== "string" || !VERSION.test(version)) return null;
  if (typeof region !== "string" || !REGION.test(region)) return null;
  if (typeof lang !== "string" || !LANG.test(lang)) return null;
  if (typeof env !== "string" || !ENV_SET.has(env)) return null;
  if (typeof day !== "string" || !isDay(day)) return null;

  const lessonPresent = "lesson" in value;
  const sourcePresent = "source" in value;
  if (name === "lesson_completed") {
    if (!lessonPresent || sourcePresent) return null;
    const lesson = value.lesson;
    if (!isLesson(lesson, LESSON_MAX)) return null;
    return { name, version, region, lang, env, day, lesson, source: "" };
  }
  if (name === "lesson_step") {
    if (!lessonPresent || !sourcePresent) return null;
    const lesson = value.lesson;
    const source = value.source;
    if (!isLesson(lesson, STEP_LESSON_MAX)) return null;
    if (typeof source !== "string" || !STEP.test(source)) return null;
    return { name, version, region, lang, env, day, lesson, source };
  }
  const allowed = sourceSet(name);
  if (allowed) {
    if (lessonPresent || !sourcePresent) return null;
    const source = value.source;
    if (typeof source !== "string" || !allowed.has(source)) return null;
    return { name, version, region, lang, env, day, lesson: 0, source };
  }
  if (lessonPresent || sourcePresent) return null;
  return { name, version, region, lang, env, day, lesson: 0, source: "" };
}

function sourceSet(name: string): Set<string> | null {
  if (name === "paywall_shown" || name === "paywall_closed") return SOURCE_SET;
  if (name === "onboarding_step") return ONBOARDING_SET;
  if (PLAN_EVENTS.has(name)) return PLAN_SET;
  if (NOTIF_EVENTS.has(name)) return NOTIF_SET;
  if (name === "trial_renewal_off") return RENEWAL_SET;
  if (name === "cancel_reason") return REASON_SET;
  return null;
}

function isLesson(value: unknown, max: number): value is number {
  return typeof value === "number" && Number.isInteger(value) && value >= LESSON_MIN && value <= max;
}

export function isDay(value: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const [year, month, day] = value.split("-").map(Number);
  if (year < 2024 || year > 2100) return false;
  const date = new Date(Date.UTC(year, month - 1, day));
  return date.getUTCFullYear() === year && date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}
