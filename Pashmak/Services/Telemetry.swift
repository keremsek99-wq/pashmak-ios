import Foundation
import PashmakKit

/// Anonymous funnel counts, same design as Kvi (telemetry-worker/README.md). Sending is off when
/// `PashmakFunnelEndpoint` is empty, and a DEBUG build sends nothing unless `PashmakFunnelDebug` is true
/// or the `pashmak.funnel.debug` default is set. TestFlight installs are marked `env=testflight`;
/// a debug build that opts in is marked `env=debug`.
enum Telemetry {
    static func record(_ event: FunnelEvent) {
        Task { await log.record(event) }
    }

    /// First launch of this install, and at most one open per UTC day. Both no-op once they have been counted.
    /// Also retries anything an earlier launch could not send.
    static func noteActive() {
        record(.firstLaunch)
        record(.appOpen)
        Task { await log.flush() }
    }

    private static let log: FunnelLog = {
        let endpoint = FunnelEndpoint.url(from: Bundle.main.object(forInfoDictionaryKey: "PashmakFunnelEndpoint") as? String)
        return FunnelLog(
            endpoint: endpoint,
            enabled: endpoint != nil && sendingAllowed,
            context: { context() },
            store: UserDefaultsFunnelStore(),
            transport: URLSessionFunnelTransport()
        )
    }()

    private static var sendingAllowed: Bool {
        #if DEBUG
        // Screenshot runs never send.
        if Demo.screen != nil { return false }
        let fromPlist = (Bundle.main.object(forInfoDictionaryKey: "PashmakFunnelDebug") as? Bool) == true
        return fromPlist || UserDefaults.standard.bool(forKey: "pashmak.funnel.debug")
        #else
        return true
        #endif
    }

    private static func context() -> FunnelContext {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        #if DEBUG
        let distribution = "debug"
        #else
        // TestFlight installs carry a sandbox receipt; App Store installs do not.
        let sandbox = Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        let distribution = sandbox ? "testflight" : "appstore"
        #endif
        return FunnelContext(
            version: version,
            region: Locale.current.region?.identifier,
            language: L.language.rawValue,
            env: distribution,
            day: FunnelDimensions.utcDay(Date())
        )
    }
}

private struct URLSessionFunnelTransport: FunnelTransport {
    func send(_ body: Data, to endpoint: URL) async -> FunnelSendResult {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        request.timeoutInterval = 15
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return .retry }
            if (200..<300).contains(http.statusCode) { return .accepted }
            // A refused body will never succeed; a busy or broken server might.
            if http.statusCode == 429 || (500..<600).contains(http.statusCode) { return .retry }
            return .rejected
        } catch {
            return .retry
        }
    }
}
