/// A passage can have two independent recordings. Build the controls from the
/// clips actually present on this device, including on partial/offline builds.
public struct ReadingAudio: Equatable, Sendable {
    public let written: String?
    public let spoken: String?

    public init(_ line: Line, hasClip: (String) -> Bool) {
        written = hasClip(line.text) ? line.text : nil
        if let other = line.spoken, other != line.text, hasClip(other) {
            spoken = other
        } else {
            spoken = nil
        }
    }

    public var preferred: String? { spoken ?? written }
    public var canCompare: Bool { written != nil && spoken != nil }
}

/// Keep the voice constant when switching between forms. Repeating the same
/// form switches to the other voice without adding a voice picker.
public struct ReadingVoice: Sendable {
    private var lastText: String?
    private var alternate = false

    public init() {}

    public mutating func useAlternate(for text: String) -> Bool {
        if lastText == text { alternate.toggle() }
        lastText = text
        return alternate
    }
}
