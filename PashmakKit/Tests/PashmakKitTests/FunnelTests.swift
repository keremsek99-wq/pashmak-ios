import XCTest
@testable import PashmakKit

final class FunnelTests: XCTestCase {
    func testAllowedNamesAreTheFunnelAndNothingElse() {
        XCTAssertEqual(
            FunnelEvent.allowedNames,
            [
                "first_launch", "app_open", "onboarding_step", "onboarding_done", "lesson_step", "lesson_completed",
                "free_limit_reached", "paywall_shown", "buy_tapped", "trial_started", "purchase_success",
                "purchase_failed", "purchase_cancelled", "restore_tapped", "restore_success",
                "reading_completed", "reglaze_done", "name_card_made",
                "paywall_closed", "plan_selected", "notif_allowed", "notif_denied",
                "trial_renewal_off", "cancel_reason"
            ]
        )
        XCTAssertEqual(FunnelSource.allowed, ["lesson", "reading", "settings", "onboarding"])
        XCTAssertEqual(FunnelOnboarding.allowed, ["word", "read", "why"])
        XCTAssertEqual(FunnelPlan.allowed, ["yearly", "monthly", "lifetime"])
        XCTAssertEqual(FunnelNotif.allowed, ["lesson", "trial", "settings"])
        XCTAssertEqual(FunnelRenewal.days, ["d0", "d1", "d2", "d3", "d4", "d5", "d6"])
        XCTAssertEqual(FunnelRenewal.reasons, ["price", "time", "fit", "trying", "later", "skip"])
    }

    func testPayloadCarriesOnlyCoarseDimensions() throws {
        let lesson = FunnelRecord(
            name: "lesson_completed", version: "1.2.0", region: "US", lang: "en",
            env: "appstore", day: "2026-12-14", lesson: 2, source: nil
        )
        let paywall = FunnelRecord(
            name: "paywall_shown", version: "1.2.0", region: "US", lang: "en",
            env: "testflight", day: "2026-12-14", lesson: nil, source: "lesson"
        )
        let data = try FunnelEncoding.data(events: [lesson, paywall])
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        let events = json["events"] as! [[String: Any]]

        XCTAssertEqual(Set(json.keys), ["events"])
        XCTAssertEqual(Set(events[0].keys), ["day", "env", "lang", "lesson", "name", "region", "version"])
        XCTAssertEqual(events[0]["lesson"] as? Int, 2)
        XCTAssertNil(events[0]["source"])
        XCTAssertEqual(Set(events[1].keys), ["day", "env", "lang", "name", "region", "source", "version"])
        XCTAssertEqual(events[1]["source"] as? String, "lesson")
        XCTAssertEqual(events[1]["env"] as? String, "testflight")

        let text = String(decoding: data, as: UTF8.self).lowercased()
        for banned in ["idfa", "idfv", "uuid", "device", "advertising", "fingerprint", "user_id", "userid"] {
            XCTAssertFalse(text.contains(banned), banned)
        }
    }

    func testDimensionsAreCoarseAndEnvIsOnlyTheKnownSet() {
        XCTAssertEqual(FunnelDimensions.region("us"), "US")
        XCTAssertEqual(FunnelDimensions.region("TR"), "TR")
        XCTAssertEqual(FunnelDimensions.region("USA"), "ZZ")
        XCTAssertEqual(FunnelDimensions.region(nil), "ZZ")
        XCTAssertEqual(FunnelDimensions.region(""), "ZZ")

        XCTAssertEqual(FunnelDimensions.language("tr-TR"), "tr")
        XCTAssertEqual(FunnelDimensions.language("EN"), "en")
        XCTAssertEqual(FunnelDimensions.language("zh-Hans"), "zh")
        XCTAssertEqual(FunnelDimensions.language(""), "und")
        XCTAssertEqual(FunnelDimensions.language(nil), "und")

        XCTAssertEqual(FunnelDimensions.version("1.0.8"), "1.0.8")
        XCTAssertEqual(FunnelDimensions.version(" 1.0.8 (1) "), "1.0.81")
        XCTAssertEqual(FunnelDimensions.version(""), "0")

        XCTAssertEqual(FunnelDimensions.env("appstore"), "appstore")
        XCTAssertEqual(FunnelDimensions.env("testflight"), "testflight")
        XCTAssertEqual(FunnelDimensions.env("debug"), "debug")
        XCTAssertNil(FunnelDimensions.env("AppStore"))
        XCTAssertNil(FunnelDimensions.env("sandbox"))

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 23))!
        XCTAssertEqual(FunnelDimensions.utcDay(date), "2026-12-14")
        XCTAssertTrue(FunnelDimensions.isDay("2026-12-14"))
        XCTAssertFalse(FunnelDimensions.isDay("2026-13-01"))
        XCTAssertFalse(FunnelDimensions.isDay("14-12-2026"))
    }

    func testEndpointMustBeHTTPSAndBlankDisablesSending() {
        XCTAssertNil(FunnelEndpoint.url(from: nil))
        XCTAssertNil(FunnelEndpoint.url(from: ""))
        XCTAssertNil(FunnelEndpoint.url(from: "   "))
        XCTAssertNil(FunnelEndpoint.url(from: "http://counts.example/e"))
        XCTAssertNil(FunnelEndpoint.url(from: "not a url"))
        XCTAssertEqual(FunnelEndpoint.url(from: " https://counts.example/e ")?.absoluteString, "https://counts.example/e")
    }

    func testDisabledOrUnconfiguredLogStoresNothing() async {
        let off = Harness(enabled: false, endpoint: "https://counts.example/e")
        await off.log.record(.firstLaunch)
        XCTAssertTrue(off.store.memory.pending.isEmpty)
        XCTAssertFalse(off.store.memory.firstLaunch)
        XCTAssertTrue(off.transport.sent.isEmpty)

        let unconfigured = Harness(enabled: true, endpoint: nil)
        await unconfigured.log.record(.appOpen)
        XCTAssertTrue(unconfigured.store.memory.pending.isEmpty)
        XCTAssertTrue(unconfigured.transport.sent.isEmpty)
    }

    func testOncePerInstallAndOncePerDay() async {
        let harness = Harness()
        harness.transport.result = .retry

        await harness.log.record(.firstLaunch)
        await harness.log.record(.firstLaunch)
        await harness.log.record(.appOpen)
        await harness.log.record(.appOpen)
        await harness.log.record(.onboardingDone)
        await harness.log.record(.onboardingDone)
        await harness.log.record(.freeLimitReached)
        await harness.log.record(.freeLimitReached)

        XCTAssertEqual(
            harness.store.memory.pending.map(\.name),
            ["first_launch", "app_open", "onboarding_done", "free_limit_reached"]
        )

        harness.day = "2026-12-15"
        await harness.log.record(.appOpen)
        await harness.log.record(.firstLaunch)
        XCTAssertEqual(Array(harness.store.memory.pending.map(\.name).suffix(1)), ["app_open"])
        XCTAssertEqual(harness.store.memory.pending.filter { $0.name == "app_open" }.map(\.day), ["2026-12-14", "2026-12-15"])
    }

    func testLessonCompletionsAreOncePerLessonAndPaywallKeepsItsSource() async {
        let harness = Harness()
        harness.transport.result = .retry

        await harness.log.record(.lessonCompleted(0))
        await harness.log.record(.lessonCompleted(65))
        await harness.log.record(.lessonCompleted(1))
        await harness.log.record(.lessonCompleted(1))
        await harness.log.record(.lessonCompleted(3))
        await harness.log.record(.paywallShown("email"))
        await harness.log.record(.paywallShown(FunnelSource.lesson))
        await harness.log.record(.paywallShown(FunnelSource.settings))
        // The same person opening it again from the same place is not another view.
        await harness.log.record(.paywallShown(FunnelSource.lesson))
        await harness.log.record(.paywallShown(FunnelSource.reading))

        XCTAssertEqual(harness.store.memory.pending.map(\.name), ["lesson_completed", "lesson_completed", "paywall_shown", "paywall_shown", "paywall_shown"])
        XCTAssertEqual(harness.store.memory.pending.map(\.lesson), [1, 3, nil, nil, nil])
        XCTAssertEqual(harness.store.memory.pending.map(\.source), [nil, nil, "lesson", "settings", "reading"])
        XCTAssertEqual(harness.store.memory.lessons, [1, 3])
        XCTAssertEqual(harness.store.memory.paywallSources, ["lesson", "settings", "reading"])
    }

    func testLessonStepsAreOncePerStepAndOnlyInTheFreeSessions() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.lessonStep(1, "meet1"))
        await harness.log.record(.lessonStep(1, "meet1"))
        await harness.log.record(.lessonStep(1, "pick2"))
        await harness.log.record(.lessonStep(1, "review1"))
        await harness.log.record(.lessonStep(6, "win"))
        await harness.log.record(.lessonStep(7, "meet1"))
        await harness.log.record(.lessonStep(0, "meet1"))
        await harness.log.record(.lessonStep(1, "jump"))
        await harness.log.record(.lessonStep(1, "read10"))
        await harness.log.record(.lessonStep(1, "meet0"))
        await harness.log.record(FunnelEvent(name: "lesson_step", lesson: 1))

        XCTAssertEqual(harness.store.memory.pending.map(\.name), Array(repeating: "lesson_step", count: 4))
        XCTAssertEqual(harness.store.memory.pending.map(\.lesson), [1, 1, 1, 6])
        XCTAssertEqual(harness.store.memory.pending.map(\.source), ["meet1", "pick2", "review1", "win"])
        XCTAssertEqual(harness.store.memory.steps, ["1:meet1", "1:pick2", "1:review1", "6:win"])
    }

    func testStepKeysAreAKindWithItsRoundOrAOnceStep() {
        for key in ["meet1", "pick2", "build3", "read9", "review1", "line", "message", "win"] {
            XCTAssertTrue(FunnelStep.isValid(key), key)
        }
        for key in ["", "meet", "meet0", "meet10", "line1", "win2", "find1", "Meet1", "meet-1", "1meet"] {
            XCTAssertFalse(FunnelStep.isValid(key), key)
        }
        // Units 1 and 2 are free: six sessions, and the worker accepts steps for exactly these.
        XCTAssertEqual(FunnelStep.lessons.upperBound, Access.freeSessionCount)
    }

    func testStepKeysCountRoundsPerKindAndWarmUpsAreReviews() {
        let baba = Word("بابا", "dad", tr: "baba")
        let nan = Word("نان", "bread", tr: "ekmek")
        let steps: [Step] = [
            .pick("ب", reviewID: "l:ب"),
            .meet("م"), .pick("م", reviewID: nil),
            .meet("ن"), .pick("ن", reviewID: nil),
            .build(baba),
            .read(baba, reviewID: nil), .read(nan, reviewID: nil),
            .read(nan, reviewID: "w:نان")
        ]
        let keys = steps.indices.map { FunnelStep.key(for: steps, at: $0) }
        XCTAssertEqual(keys, ["review1", "meet1", "pick1", "meet2", "pick2", "build1", "read1", "read2", "review2"])
        XCTAssertNil(FunnelStep.key(for: steps, at: steps.count))
        for key in keys { XCTAssertTrue(FunnelStep.isValid(key ?? ""), key ?? "nil") }

        let long = Array(repeating: Step.read(baba, reviewID: nil), count: 10)
        XCTAssertEqual(FunnelStep.key(for: long, at: 8), "read9")
        XCTAssertNil(FunnelStep.key(for: long, at: 9))
    }

    func testSessionNumbersRunAcrossUnitsAndOnlyFreeSessionsSendSteps() {
        let first = Curriculum.sessions(for: 1)
        let second = Curriculum.sessions(for: 2)
        let third = Curriculum.sessions(for: 3)
        XCTAssertEqual(first.map(FunnelLesson.number(for:)), [1, 2, 3])
        XCTAssertEqual(second.map(FunnelLesson.number(for:)), [4, 5, 6])
        XCTAssertEqual(third.map(FunnelLesson.number(for:)), [7, 8, 9])
        XCTAssertTrue((first + second).allSatisfy(FunnelLesson.tracksSteps))
        XCTAssertFalse(third.contains(where: FunnelLesson.tracksSteps))
        let last = Curriculum.units.flatMap { Curriculum.sessions(for: $0.id) }.map(FunnelLesson.number(for:))
        XCTAssertEqual(last, Array(1...last.count))
        XCTAssertTrue(FunnelDimensions.lessonRange.contains(last.last ?? 0))
    }

    func testOnboardingStepsAreOncePerScreen() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.onboardingStep(FunnelOnboarding.word))
        await harness.log.record(.onboardingStep(FunnelOnboarding.word))
        await harness.log.record(.onboardingStep(FunnelOnboarding.read))
        await harness.log.record(.onboardingStep("name"))
        await harness.log.record(.onboardingStep(FunnelOnboarding.why))
        XCTAssertEqual(harness.store.memory.pending.map(\.source), ["word", "read", "why"])
        XCTAssertEqual(harness.store.memory.onboardingSteps, ["word", "read", "why"])
    }

    func testBuyIsOncePerPersonAndPurchaseOutcomesAreCountedEveryTime() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.buyTapped("weekly"))
        await harness.log.record(.buyTapped("yearly"))
        await harness.log.record(.purchaseCancelled)
        await harness.log.record(.buyTapped("monthly"))
        await harness.log.record(.purchaseFailed)
        await harness.log.record(.trialStarted("yearly"))
        await harness.log.record(.purchaseSuccess("lifetime"))
        await harness.log.record(.purchaseSuccess("weekly"))
        await harness.log.record(.restoreTapped)
        await harness.log.record(.restoreSuccess)
        await harness.log.record(.readingCompleted)
        await harness.log.record(.readingCompleted)
        await harness.log.record(.reglazeDone)
        await harness.log.record(.nameCardMade)

        XCTAssertEqual(
            harness.store.memory.pending.map(\.name),
            ["buy_tapped", "purchase_cancelled", "purchase_failed", "trial_started", "purchase_success",
             "restore_tapped", "restore_success", "reading_completed", "reading_completed", "reglaze_done", "name_card_made"]
        )
        XCTAssertEqual(
            harness.store.memory.pending.map(\.source),
            ["yearly", nil, nil, "yearly", "lifetime", nil, nil, nil, nil, nil, nil]
        )
        XCTAssertTrue(harness.store.memory.buyTapped)
        XCTAssertTrue(harness.store.memory.pending.allSatisfy { $0.lesson == nil })
    }

    func testPaywallClosesAndPlanPicksAreOncePerPersonAndNotificationAnswersKeepWhereAsked() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.paywallClosed(FunnelSource.lesson))
        await harness.log.record(.paywallClosed(FunnelSource.lesson))
        await harness.log.record(.paywallClosed("email"))
        await harness.log.record(.paywallClosed(FunnelSource.settings))
        await harness.log.record(.planSelected("monthly"))
        await harness.log.record(.planSelected("monthly"))
        await harness.log.record(.planSelected("weekly"))
        await harness.log.record(.planSelected("lifetime"))
        await harness.log.record(.notifAnswered(true, FunnelNotif.lesson))
        await harness.log.record(.notifAnswered(false, FunnelNotif.trial))
        await harness.log.record(.notifAnswered(true, "onboarding"))
        await harness.log.record(FunnelEvent(name: "notif_denied"))

        XCTAssertEqual(
            harness.store.memory.pending.map(\.name),
            ["paywall_closed", "paywall_closed", "plan_selected", "plan_selected", "notif_allowed", "notif_denied"]
        )
        XCTAssertEqual(harness.store.memory.pending.map(\.source), ["lesson", "settings", "monthly", "lifetime", "lesson", "trial"])
        XCTAssertTrue(harness.store.memory.pending.allSatisfy { $0.lesson == nil })
        XCTAssertEqual(harness.store.memory.paywallClosed, ["lesson", "settings"])
        XCTAssertEqual(harness.store.memory.plansSelected, ["monthly", "lifetime"])
    }

    func testRenewalOffAndItsReasonAreCountedOncePerPerson() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.trialRenewalOff(day: 0))
        await harness.log.record(.trialRenewalOff(day: 3))
        await harness.log.record(.trialRenewalOff(day: 9))
        await harness.log.record(.cancelReason("email"))
        await harness.log.record(.cancelReason("later"))
        await harness.log.record(.cancelReason("price"))

        XCTAssertEqual(harness.store.memory.pending.map(\.name), ["trial_renewal_off", "cancel_reason"])
        XCTAssertEqual(harness.store.memory.pending.map(\.source), ["d0", "later"])
        XCTAssertTrue(harness.store.memory.renewalOff)
        XCTAssertTrue(harness.store.memory.cancelReason)
    }

    func testAMemorySavedBeforeTheNewerFieldsStillLoads() throws {
        // As 1.2.0 saves it: no paywallClosed or plansSelected.
        let old = """
        {"firstLaunch":true,"appOpenDay":"2026-12-26","onboarding":true,"onboardingSteps":["word","read","why"],
         "freeLimit":false,"lessons":[1,2],"paywallSources":["lesson"],"buyTapped":false,"steps":["1:meet1"],"pending":[]}
        """
        let memory = try JSONDecoder().decode(FunnelMemory.self, from: Data(old.utf8))
        XCTAssertTrue(memory.firstLaunch)
        XCTAssertEqual(memory.appOpenDay, "2026-12-26")
        XCTAssertEqual(memory.lessons, [1, 2])
        XCTAssertEqual(memory.paywallSources, ["lesson"])
        XCTAssertEqual(memory.steps, ["1:meet1"])
        XCTAssertEqual(memory.paywallClosed, [])
        XCTAssertEqual(memory.plansSelected, [])
        XCTAssertFalse(memory.renewalOff)
        XCTAssertFalse(memory.cancelReason)
    }

    func testUnknownNamesAndBadContextAreDropped() async {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(FunnelEvent(name: "screen_view"))
        harness.context.env = "sandbox"
        await harness.log.record(.restoreTapped)
        harness.context.env = "appstore"
        harness.context.day = "yesterday"
        await harness.log.record(.restoreTapped)
        XCTAssertTrue(harness.store.memory.pending.isEmpty)

        harness.context.day = "2026-12-14"
        harness.context.region = "United States"
        harness.context.language = "english"
        await harness.log.record(.restoreTapped)
        XCTAssertEqual(harness.store.memory.pending.first?.region, "ZZ")
        XCTAssertEqual(harness.store.memory.pending.first?.lang, "und")
        XCTAssertEqual(harness.store.memory.pending.first?.version, "1.2.0")
    }

    func testAcceptedFlushClearsTheBatchAndRejectedDropsIt() async throws {
        let harness = Harness()
        harness.transport.result = .accepted
        await harness.log.record(.buyTapped("yearly"))
        XCTAssertTrue(harness.store.memory.pending.isEmpty)
        XCTAssertEqual(harness.transport.sent.count, 1)
        let sent = try JSONSerialization.jsonObject(with: harness.transport.sent[0]) as! [String: Any]
        let events = sent["events"] as! [[String: Any]]
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0]["name"] as? String, "buy_tapped")
        XCTAssertEqual(events[0]["source"] as? String, "yearly")
        XCTAssertEqual(events[0]["env"] as? String, "appstore")
        XCTAssertEqual(harness.transport.endpoints, ["https://counts.example/e"])

        harness.transport.result = .rejected
        await harness.log.record(.restoreTapped)
        XCTAssertTrue(harness.store.memory.pending.isEmpty)
        XCTAssertEqual(harness.transport.sent.count, 2)
    }

    func testRetryKeepsTheQueueAndTheNextFlushSendsIt() async throws {
        let harness = Harness()
        harness.transport.result = .retry
        await harness.log.record(.buyTapped("monthly"))
        XCTAssertEqual(harness.store.memory.pending.map(\.name), ["buy_tapped"])

        harness.transport.result = .accepted
        await harness.log.record(.restoreTapped)
        XCTAssertTrue(harness.store.memory.pending.isEmpty)
        XCTAssertEqual(harness.transport.sent.count, 2)
        let second = try JSONSerialization.jsonObject(with: harness.transport.sent[1]) as! [String: Any]
        let events = second["events"] as! [[String: Any]]
        XCTAssertEqual(events.map { $0["name"] as? String }, ["buy_tapped", "restore_tapped"])
    }

    func testTheQueueStopsGrowingWhenItIsFull() async {
        let harness = Harness()
        harness.transport.result = .retry
        for _ in 0..<(FunnelLog.pendingCap + 5) {
            await harness.log.record(.purchaseCancelled)
        }
        XCTAssertEqual(harness.store.memory.pending.count, FunnelLog.pendingCap)
    }

    func testMemoryRoundTripsThroughUserDefaults() {
        let suite = "pashmak.funnel.tests.\(UUID().uuidString)"
        let store = UserDefaultsFunnelStore(suiteName: suite)
        var memory = FunnelMemory()
        memory.firstLaunch = true
        memory.appOpenDay = "2026-12-14"
        memory.onboarding = true
        memory.freeLimit = true
        memory.lessons = [1, 2, 3]
        memory.onboardingSteps = ["word", "read"]
        memory.paywallSources = ["settings", "lesson"]
        memory.buyTapped = true
        memory.steps = ["1:meet1", "1:win"]
        memory.paywallClosed = ["lesson"]
        memory.plansSelected = ["monthly"]
        memory.pending = [
            FunnelRecord(
                name: "paywall_shown", version: "1.2.0", region: "DE", lang: "de",
                env: "appstore", day: "2026-12-14", lesson: nil, source: "settings"
            )
        ]
        store.save(memory)
        XCTAssertEqual(store.load(), memory)
        UserDefaults().removePersistentDomain(forName: suite)
    }
}

/// A fixed clock and an in-memory queue, so tests never touch the network or the device.
private final class Harness: @unchecked Sendable {
    let store = MemoryFunnelStore()
    let transport = ScriptedTransport()
    let log: FunnelLog
    var context: FunnelContext
    var day: String {
        get { context.day }
        set { context.day = newValue }
    }

    init(enabled: Bool = true, endpoint: String? = "https://counts.example/e") {
        context = FunnelContext(version: "1.2.0", region: "US", language: "en", env: "appstore", day: "2026-12-14")
        let mirror = ContextMirror()
        log = FunnelLog(
            endpoint: endpoint.flatMap { FunnelEndpoint.url(from: $0) },
            enabled: enabled,
            context: { mirror.current },
            store: store,
            transport: transport
        )
        mirror.owner = self
    }
}

private final class ContextMirror: @unchecked Sendable {
    weak var owner: Harness?
    var current: FunnelContext {
        owner?.context ?? FunnelContext(version: "0", region: nil, language: nil, env: "appstore", day: "2026-12-14")
    }
}

private final class MemoryFunnelStore: FunnelStoring, @unchecked Sendable {
    var memory = FunnelMemory()
    func load() -> FunnelMemory { memory }
    func save(_ memory: FunnelMemory) { self.memory = memory }
}

private final class ScriptedTransport: FunnelTransport, @unchecked Sendable {
    var result: FunnelSendResult = .accepted
    var sent: [Data] = []
    var endpoints: [String] = []

    func send(_ body: Data, to endpoint: URL) async -> FunnelSendResult {
        sent.append(body)
        endpoints.append(endpoint.absoluteString)
        return result
    }
}
