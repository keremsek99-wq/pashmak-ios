/// One visit to the offer from a locked courtyard item. The item can be
/// consumed only after dismissal, while entitlement is still active.
public struct PlusReturn<Target> {
    private enum State {
        case idle, presented(Target), cancelled, unlocked(Target)
    }

    private var state: State = .idle

    public init() {}

    public var isPresented: Bool {
        if case .presented = state { return true }
        return false
    }

    public mutating func present(_ target: Target) {
        guard case .idle = state else { return }
        state = .presented(target)
    }

    /// SwiftUI may also send a binding write during dismissal. The first
    /// decision wins, including a manual close before a delayed approval.
    public mutating func close(unlocked: Bool) {
        guard case .presented(let target) = state else { return }
        state = unlocked ? .unlocked(target) : .cancelled
    }

    public mutating func take(hasPlus: Bool) -> Target? {
        defer { state = .idle }
        guard hasPlus, case .unlocked(let target) = state else { return nil }
        return target
    }
}
