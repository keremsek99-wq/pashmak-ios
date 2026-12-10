import Foundation
import TelemetryDeck

/// Anonymous usage signals through TelemetryDeck: no account, no advertising ID, no personal data.
/// Does nothing until an app ID is set in Info.plist (TelemetryDeckAppID).
enum Analytics {
    private static var started = false

    static func start() {
        guard let id = Bundle.main.object(forInfoDictionaryKey: "TelemetryDeckAppID") as? String,
              !id.isEmpty, !id.hasPrefix("$(") else { return }
        TelemetryDeck.initialize(config: .init(appID: id))
        started = true
    }

    /// Event names from the curriculum doc: first_word_read, session_complete, unit_complete,
    /// reglaze_done, paywall_view, trial_start.
    static func signal(_ name: String, _ parameters: [String: String] = [:]) {
        guard started else { return }
        TelemetryDeck.signal(name, parameters: parameters)
    }
}
