import Foundation

/// When to show Apple's rating prompt: on the finish screen of a unit, at most once per app version.
/// Apple decides whether the prompt actually appears and caps it at three times a year.
public enum ReviewAsk {
    public static let defaultsKey = "pashmak.review.askedVersion"

    public static func shouldAsk(unitDone: Bool, askedVersion: String?, version: String) -> Bool {
        guard unitDone, !version.isEmpty else { return false }
        return askedVersion != version
    }
}
