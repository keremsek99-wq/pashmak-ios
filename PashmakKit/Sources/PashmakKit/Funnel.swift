import Foundation

/// Anonymous funnel counts. A record is an event name plus coarse dimensions
/// (app version, region code, UI language, distribution, UTC day, and sometimes
/// a session number or a source). It never carries an identifier.
public struct FunnelEvent: Equatable, Sendable {
    public var name: String
    public var lesson: Int?
    public var source: String?

    public init(name: String, lesson: Int? = nil, source: String? = nil) {
        self.name = name
        self.lesson = lesson
        self.source = source
    }

    /// The only names the queue will store. The worker allow-list (telemetry-worker/src/validate.ts) is the same set.
    public static let allowedNames: Set<String> = [
        "first_launch", "app_open", "onboarding_step", "onboarding_done", "lesson_step", "lesson_completed",
        "free_limit_reached", "paywall_shown", "buy_tapped", "trial_started", "purchase_success",
        "purchase_failed", "purchase_cancelled", "restore_tapped", "restore_success",
        "reading_completed", "reglaze_done", "name_card_made",
        "paywall_closed", "plan_selected", "notif_allowed", "notif_denied",
        "trial_renewal_off", "cancel_reason"
    ]

    public static let firstLaunch = FunnelEvent(name: "first_launch")
    public static let appOpen = FunnelEvent(name: "app_open")
    public static let onboardingDone = FunnelEvent(name: "onboarding_done")
    public static let freeLimitReached = FunnelEvent(name: "free_limit_reached")
    public static let purchaseFailed = FunnelEvent(name: "purchase_failed")
    public static let purchaseCancelled = FunnelEvent(name: "purchase_cancelled")
    public static let restoreTapped = FunnelEvent(name: "restore_tapped")
    public static let restoreSuccess = FunnelEvent(name: "restore_success")
    public static let readingCompleted = FunnelEvent(name: "reading_completed")
    public static let reglazeDone = FunnelEvent(name: "reglaze_done")
    public static let nameCardMade = FunnelEvent(name: "name_card_made")

    /// A first-run screen: `word` (first word shown), `read` (first word read), `why` (reason question shown).
    public static func onboardingStep(_ step: String) -> FunnelEvent {
        FunnelEvent(name: "onboarding_step", source: step)
    }

    public static func lessonCompleted(_ lesson: Int) -> FunnelEvent {
        FunnelEvent(name: "lesson_completed", lesson: lesson)
    }

    public static func paywallShown(_ source: String) -> FunnelEvent {
        FunnelEvent(name: "paywall_shown", source: source)
    }

    /// A step of a free session reached on the first pass, by kind and round ("meet1", "read3", "win"),
    /// so the funnel shows where inside a session learners stop.
    public static func lessonStep(_ lesson: Int, _ step: String) -> FunnelEvent {
        FunnelEvent(name: "lesson_step", lesson: lesson, source: step)
    }

    public static func buyTapped(_ plan: String) -> FunnelEvent {
        FunnelEvent(name: "buy_tapped", source: plan)
    }

    public static func trialStarted(_ plan: String) -> FunnelEvent {
        FunnelEvent(name: "trial_started", source: plan)
    }

    public static func purchaseSuccess(_ plan: String) -> FunnelEvent {
        FunnelEvent(name: "purchase_success", source: plan)
    }

    /// The paywall was closed without a purchase, by where it was opened from (FunnelSource).
    public static func paywallClosed(_ source: String) -> FunnelEvent {
        FunnelEvent(name: "paywall_closed", source: source)
    }

    /// A plan the learner picked on the paywall, other than the one already selected (FunnelPlan).
    public static func planSelected(_ plan: String) -> FunnelEvent {
        FunnelEvent(name: "plan_selected", source: plan)
    }

    /// The app saw a free week whose renewal is off, by the day of the week it saw it (FunnelRenewal.days).
    public static func trialRenewalOff(day: Int) -> FunnelEvent {
        FunnelEvent(name: "trial_renewal_off", source: "d\(day)")
    }

    /// The learner's answer to "what made you turn off renewal?" (FunnelRenewal.reasons).
    public static func cancelReason(_ reason: String) -> FunnelEvent {
        FunnelEvent(name: "cancel_reason", source: reason)
    }

    /// The answer to the system notification prompt, by where it was asked (FunnelNotif).
    public static func notifAnswered(_ allowed: Bool, _ source: String) -> FunnelEvent {
        FunnelEvent(name: allowed ? "notif_allowed" : "notif_denied", source: source)
    }
}

/// The session number the funnel uses: unit 1 session 1 is 1, unit 8 session 3 is 24.
public enum FunnelLesson {
    public static func number(for plan: SessionPlan) -> Int {
        (plan.unit - 1) * 3 + plan.index + 1
    }

    /// Whether `lesson_step` is sent for this session: only the free ones.
    public static func tracksSteps(_ plan: SessionPlan) -> Bool {
        FunnelStep.lessons.contains(number(for: plan))
    }
}

/// The steps of a free session that `lesson_step` may name: a kind with its round (1 to 9), or a step a session has once.
public enum FunnelStep {
    /// Units 1 and 2, three sessions each. The worker's STEP_LESSON_MAX is the same number.
    public static let lessons = 1...6
    public static let single: Set<String> = ["line", "message", "win"]
    public static let numbered: Set<String> = ["meet", "pick", "build", "read", "review"]
    public static let win = "win"

    public static func isValid(_ key: String) -> Bool {
        if single.contains(key) { return true }
        guard let last = key.last, let round = last.wholeNumberValue, (1...9).contains(round) else { return false }
        return numbered.contains(String(key.dropLast()))
    }

    /// The step at `index`, named by its kind and how many steps of that kind came before it, or nil past round 9.
    /// A warm-up tile (a pick or read with a review ID) is a `review` step.
    public static func key(for steps: [Step], at index: Int) -> String? {
        guard steps.indices.contains(index) else { return nil }
        let kind = Self.kind(of: steps[index])
        if single.contains(kind) { return kind }
        let round = steps[...index].filter { Self.kind(of: $0) == kind }.count
        guard (1...9).contains(round) else { return nil }
        return "\(kind)\(round)"
    }

    static func kind(of step: Step) -> String {
        switch step {
        case .meet: return "meet"
        case .pick(_, let review): return review == nil ? "pick" : "review"
        case .build: return "build"
        case .read(_, let review): return review == nil ? "read" : "review"
        case .line: return "line"
        case .message: return "message"
        }
    }
}

/// Where a paywall was opened from. Anything else is dropped, not stored.
public enum FunnelSource {
    /// A locked session on the courtyard.
    public static let lesson = "lesson"
    /// A locked reading.
    public static let reading = "reading"
    public static let settings = "settings"
    public static let onboarding = "onboarding"
    public static let allowed: Set<String> = [lesson, reading, settings, onboarding]
}

/// The first-run screens `onboarding_step` may name.
public enum FunnelOnboarding {
    public static let word = "word"
    public static let read = "read"
    public static let why = "why"
    public static let allowed: Set<String> = [word, read, why]
}

/// The plan names sent with `buy_tapped`, `plan_selected`, `trial_started` and `purchase_success`.
public enum FunnelPlan {
    public static let allowed: Set<String> = ["yearly", "monthly", "lifetime"]
}

/// Sources for a free week with renewal off: the day the app saw it, and the answer to why.
public enum FunnelRenewal {
    public static let days: Set<String> = Set((0...6).map { "d\($0)" })
    public static let reasons: Set<String> = Set(TrialRenewal.reasons + [TrialRenewal.skip])
}

/// Where the system notification prompt was asked: the reminder offer after a session (`lesson`),
/// the start of the free week (`trial`), or the reminder switch in Settings.
public enum FunnelNotif {
    public static let lesson = "lesson"
    public static let trial = "trial"
    public static let settings = "settings"
    public static let allowed: Set<String> = [lesson, trial, settings]
}

public enum FunnelDimensions {
    /// ISO region code, or `ZZ` when the setting is missing or more specific than a country.
    public static func region(_ identifier: String?) -> String {
        let raw = (identifier ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard raw.count == 2, raw.allSatisfy(\.isLetter) else { return "ZZ" }
        return raw
    }

    /// The language the UI is shown in: the first subtag, two or three letters, or `und`.
    public static func language(_ code: String?) -> String {
        let primary = code?
            .split(whereSeparator: { $0 == "-" || $0 == "_" })
            .first
            .map { String($0).lowercased() } ?? ""
        guard (2...3).contains(primary.count), primary.allSatisfy(\.isLetter) else { return "und" }
        return primary
    }

    /// Marketing version, with spaces and build punctuation removed, capped at 20 characters.
    public static func version(_ raw: String) -> String {
        let cleaned = raw.filter { $0.isLetter || $0.isNumber || $0 == "." || $0 == "_" || $0 == "-" }
        let clipped = String(cleaned.prefix(20))
        return clipped.isEmpty ? "0" : clipped
    }

    /// `appstore`, `testflight`, or `debug`. Anything else is refused so a typo cannot land in the counts.
    public static func env(_ raw: String) -> String? {
        switch raw {
        case "appstore", "testflight", "debug": return raw
        default: return nil
        }
    }

    public static func utcDay(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 1970, parts.month ?? 1, parts.day ?? 1)
    }

    /// A real calendar day, written `yyyy-MM-dd`, inside the years the counts are willing to store.
    public static func isDay(_ value: String) -> Bool {
        let parts = value.split(separator: "-")
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
              (2024...2100).contains(year) else { return false }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else { return false }
        let back = calendar.dateComponents([.year, .month, .day], from: date)
        return back.year == year && back.month == month && back.day == day
    }

    /// Lessons the queue will attach to `lesson_completed`. Wider than today's curriculum, still bounded.
    public static let lessonRange = 1...64
}

public enum FunnelEndpoint {
    /// The ingest URL, or nil when the setting is empty or not HTTPS. Empty means sending is off.
    public static func url(from raw: String?) -> URL? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              url.scheme?.lowercased() == "https",
              let host = url.host, !host.isEmpty else { return nil }
        return url
    }
}

/// One stored count, already normalised. Absent lesson and source are omitted from the JSON.
public struct FunnelRecord: Codable, Equatable, Sendable {
    public var name: String
    public var version: String
    public var region: String
    public var lang: String
    public var env: String
    public var day: String
    public var lesson: Int?
    public var source: String?

    public init(
        name: String, version: String, region: String, lang: String, env: String, day: String,
        lesson: Int?, source: String?
    ) {
        self.name = name
        self.version = version
        self.region = region
        self.lang = lang
        self.env = env
        self.day = day
        self.lesson = lesson
        self.source = source
    }

    enum CodingKeys: String, CodingKey {
        case name, version, region, lang, env, day, lesson, source
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(version, forKey: .version)
        try container.encode(region, forKey: .region)
        try container.encode(lang, forKey: .lang)
        try container.encode(env, forKey: .env)
        try container.encode(day, forKey: .day)
        try container.encodeIfPresent(lesson, forKey: .lesson)
        try container.encodeIfPresent(source, forKey: .source)
    }
}

public enum FunnelEncoding {
    /// `{"events":[...]}`. Keys are sorted so a test can read them back.
    public static func data(events: [FunnelRecord]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(Body(events: events))
    }

    private struct Body: Encodable {
        var events: [FunnelRecord]
    }
}

/// What this install has already counted, plus the events still waiting to be sent.
/// Kept on the device only. Nothing in here is an identifier, and it is not copied to iCloud.
public struct FunnelMemory: Codable, Equatable, Sendable {
    public var firstLaunch = false
    public var appOpenDay: String?
    public var onboarding = false
    /// First-run screens already reported.
    public var onboardingSteps: [String] = []
    public var freeLimit = false
    public var lessons: [Int] = []
    /// Paywall sources this install has reported: a paywall counts once per person and source, not per opening.
    public var paywallSources: [String] = []
    /// Whether this install has tapped Buy: counted once per person; the outcomes are counted every time.
    public var buyTapped = false
    /// "lesson:step" pairs already reported.
    public var steps: [String] = []
    /// Paywall sources closed without buying: once per person and source, like `paywall_shown`.
    public var paywallClosed: [String] = []
    /// Plans picked on the paywall: once per person and plan.
    public var plansSelected: [String] = []
    /// A free week with renewal off was seen, and the reason question answered: once per person each.
    public var renewalOff = false
    public var cancelReason = false
    public var pending: [FunnelRecord] = []

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case firstLaunch, appOpenDay, onboarding, onboardingSteps, freeLimit, lessons, paywallSources,
             buyTapped, steps, paywallClosed, plansSelected, renewalOff, cancelReason, pending
    }

    /// A memory saved by an older build has no entry for the newer fields. Keep what it has,
    /// so an update never counts a person's first launch or sessions a second time.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        firstLaunch = try c.decodeIfPresent(Bool.self, forKey: .firstLaunch) ?? false
        appOpenDay = try c.decodeIfPresent(String.self, forKey: .appOpenDay)
        onboarding = try c.decodeIfPresent(Bool.self, forKey: .onboarding) ?? false
        onboardingSteps = try c.decodeIfPresent([String].self, forKey: .onboardingSteps) ?? []
        freeLimit = try c.decodeIfPresent(Bool.self, forKey: .freeLimit) ?? false
        lessons = try c.decodeIfPresent([Int].self, forKey: .lessons) ?? []
        paywallSources = try c.decodeIfPresent([String].self, forKey: .paywallSources) ?? []
        buyTapped = try c.decodeIfPresent(Bool.self, forKey: .buyTapped) ?? false
        steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        paywallClosed = try c.decodeIfPresent([String].self, forKey: .paywallClosed) ?? []
        plansSelected = try c.decodeIfPresent([String].self, forKey: .plansSelected) ?? []
        renewalOff = try c.decodeIfPresent(Bool.self, forKey: .renewalOff) ?? false
        cancelReason = try c.decodeIfPresent(Bool.self, forKey: .cancelReason) ?? false
        pending = try c.decodeIfPresent([FunnelRecord].self, forKey: .pending) ?? []
    }
}

public struct FunnelContext: Equatable, Sendable {
    public var version: String
    public var region: String?
    public var language: String?
    public var env: String
    public var day: String

    public init(version: String, region: String?, language: String?, env: String, day: String) {
        self.version = version
        self.region = region
        self.language = language
        self.env = env
        self.day = day
    }
}

public protocol FunnelStoring: Sendable {
    func load() -> FunnelMemory
    func save(_ memory: FunnelMemory)
}

public struct UserDefaultsFunnelStore: FunnelStoring, Sendable {
    private let suiteName: String?
    private let key: String

    public init(suiteName: String? = nil, key: String = "pashmak.funnel.v1") {
        self.suiteName = suiteName
        self.key = key
    }

    public func load() -> FunnelMemory {
        guard let data = defaults.data(forKey: key),
              let memory = try? JSONDecoder().decode(FunnelMemory.self, from: data) else { return FunnelMemory() }
        return memory
    }

    public func save(_ memory: FunnelMemory) {
        guard let data = try? JSONEncoder().encode(memory) else { return }
        defaults.set(data, forKey: key)
    }

    private var defaults: UserDefaults {
        if let suiteName, let suite = UserDefaults(suiteName: suiteName) { return suite }
        return .standard
    }
}

public enum FunnelSendResult: Equatable, Sendable {
    /// The server accepted the batch (including a batch it chose to ignore). Drop it.
    case accepted
    /// The body was refused and will never be accepted. Drop it.
    case rejected
    /// Network, or the server asked us to try later. Keep the batch.
    case retry
}

public protocol FunnelTransport: Sendable {
    func send(_ body: Data, to endpoint: URL) async -> FunnelSendResult
}

/// Queues events on device and posts them when it can. Recording never throws.
/// `first_launch`, `onboarding_done`, `free_limit_reached`, each first-run screen, each session number,
/// each session step, each paywall source shown or closed, each plan picked and the first Buy tap are kept once per install.
/// `app_open` is kept once per UTC day. The other events are kept every time.
public actor FunnelLog {
    public static let pendingCap = 50
    public static let batchLimit = 20

    private let endpoint: URL?
    private let enabled: Bool
    private let context: @Sendable () -> FunnelContext
    private let store: any FunnelStoring
    private let transport: any FunnelTransport
    private var memory: FunnelMemory
    private var flushing = false

    public init(
        endpoint: URL?,
        enabled: Bool,
        context: @escaping @Sendable () -> FunnelContext,
        store: any FunnelStoring,
        transport: any FunnelTransport
    ) {
        self.endpoint = endpoint
        self.enabled = enabled
        self.context = context
        self.store = store
        self.transport = transport
        self.memory = store.load()
    }

    public func record(_ event: FunnelEvent) async {
        guard enabled, endpoint != nil else { return }
        guard memory.pending.count < Self.pendingCap else { return }
        guard let record = Self.make(event, context: context(), memory: &memory) else { return }
        memory.pending.append(record)
        store.save(memory)
        await flush()
    }

    public func flush() async {
        guard enabled, let endpoint, !flushing else { return }
        flushing = true
        defer { flushing = false }
        while !memory.pending.isEmpty {
            let batch = Array(memory.pending.prefix(Self.batchLimit))
            let body: Data
            do {
                body = try FunnelEncoding.data(events: batch)
            } catch {
                return
            }
            let result = await transport.send(body, to: endpoint)
            // A record that arrived while this post was in flight sits after the batch.
            guard memory.pending.starts(with: batch) else { return }
            switch result {
            case .accepted, .rejected:
                memory.pending.removeFirst(batch.count)
                store.save(memory)
            case .retry:
                return
            }
        }
    }

    private static func make(_ event: FunnelEvent, context: FunnelContext, memory: inout FunnelMemory) -> FunnelRecord? {
        guard FunnelEvent.allowedNames.contains(event.name),
              let env = FunnelDimensions.env(context.env),
              FunnelDimensions.isDay(context.day) else { return nil }

        let lesson: Int?
        let source: String?
        switch event.name {
        case "first_launch":
            if memory.firstLaunch { return nil }
            memory.firstLaunch = true
            lesson = nil
            source = nil
        case "app_open":
            if memory.appOpenDay == context.day { return nil }
            memory.appOpenDay = context.day
            lesson = nil
            source = nil
        case "onboarding_done":
            if memory.onboarding { return nil }
            memory.onboarding = true
            lesson = nil
            source = nil
        case "free_limit_reached":
            if memory.freeLimit { return nil }
            memory.freeLimit = true
            lesson = nil
            source = nil
        case "lesson_completed":
            guard let number = event.lesson, FunnelDimensions.lessonRange.contains(number) else { return nil }
            if memory.lessons.contains(number) { return nil }
            memory.lessons.append(number)
            lesson = number
            source = nil
        case "onboarding_step":
            guard let raw = event.source, FunnelOnboarding.allowed.contains(raw) else { return nil }
            if memory.onboardingSteps.contains(raw) { return nil }
            memory.onboardingSteps.append(raw)
            lesson = nil
            source = raw
        case "paywall_shown":
            guard let raw = event.source, FunnelSource.allowed.contains(raw) else { return nil }
            if memory.paywallSources.contains(raw) { return nil }
            memory.paywallSources.append(raw)
            lesson = nil
            source = raw
        case "buy_tapped":
            guard let raw = event.source, FunnelPlan.allowed.contains(raw) else { return nil }
            if memory.buyTapped { return nil }
            memory.buyTapped = true
            lesson = nil
            source = raw
        case "trial_started", "purchase_success":
            guard let raw = event.source, FunnelPlan.allowed.contains(raw) else { return nil }
            lesson = nil
            source = raw
        case "paywall_closed":
            guard let raw = event.source, FunnelSource.allowed.contains(raw) else { return nil }
            if memory.paywallClosed.contains(raw) { return nil }
            memory.paywallClosed.append(raw)
            lesson = nil
            source = raw
        case "plan_selected":
            guard let raw = event.source, FunnelPlan.allowed.contains(raw) else { return nil }
            if memory.plansSelected.contains(raw) { return nil }
            memory.plansSelected.append(raw)
            lesson = nil
            source = raw
        case "trial_renewal_off":
            guard let raw = event.source, FunnelRenewal.days.contains(raw), !memory.renewalOff else { return nil }
            memory.renewalOff = true
            lesson = nil
            source = raw
        case "cancel_reason":
            guard let raw = event.source, FunnelRenewal.reasons.contains(raw), !memory.cancelReason else { return nil }
            memory.cancelReason = true
            lesson = nil
            source = raw
        case "notif_allowed", "notif_denied":
            // The system asks once per install, so the answer needs no memory of its own.
            guard let raw = event.source, FunnelNotif.allowed.contains(raw) else { return nil }
            lesson = nil
            source = raw
        case "lesson_step":
            guard let number = event.lesson, FunnelStep.lessons.contains(number),
                  let key = event.source, FunnelStep.isValid(key) else { return nil }
            let mark = "\(number):\(key)"
            if memory.steps.contains(mark) { return nil }
            memory.steps.append(mark)
            lesson = number
            source = key
        default:
            lesson = nil
            source = nil
        }

        return FunnelRecord(
            name: event.name,
            version: FunnelDimensions.version(context.version),
            region: FunnelDimensions.region(context.region),
            lang: FunnelDimensions.language(context.language),
            env: env,
            day: context.day,
            lesson: lesson,
            source: source
        )
    }
}
