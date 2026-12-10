import AVFoundation
import SwiftUI
import PashmakKit

/// Plays the bundled clips made by scripts/generate_audio.py (Azure neural voices fa-IR Dilara and Farid).
/// Words alternate between the two voices; letter names keep to one. The voices are generated, not recorded:
/// store text and Settings say so. Where no clip is bundled the play buttons are hidden, because iOS has
/// no Persian system voice to fall back on.
@MainActor
final class Speaker: ObservableObject {
    static let voices = ["dilara", "farid"]

    private var player: AVAudioPlayer?
    private var turn = 0
    private lazy var available: Set<String> = {
        let urls = Bundle.main.urls(forResourcesWithExtension: "mp3", subdirectory: nil) ?? []
        return Set(urls.map { $0.deletingPathExtension().lastPathComponent })
    }()

    /// Must match scripts/generate_audio.py: <voice>_<code points in hex joined by "-">.
    nonisolated static func clipName(voice: String, text: String) -> String {
        voice + "_" + text.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: "-")
    }

    var hasAnyClip: Bool { !available.isEmpty }

    func hasClip(for text: String) -> Bool {
        Self.voices.contains { available.contains(Self.clipName(voice: $0, text: text)) }
    }

    func say(_ text: String) {
        turn += 1
        let order = turn % 2 == 0 ? Self.voices : Array(Self.voices.reversed())
        guard let voice = order.first(where: { available.contains(Self.clipName(voice: $0, text: text)) }),
              let url = Bundle.main.url(forResource: Self.clipName(voice: voice, text: text), withExtension: "mp3"),
              let next = try? AVAudioPlayer(contentsOf: url) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        player?.stop()
        player = next
        next.play()
    }

    /// The letter's name, as a Persian speaker says it when spelling.
    func sayName(of char: Character) {
        guard let letter = Script.letter(char) else { return }
        say(letter.spokenName)
    }

    func hasName(of char: Character) -> Bool {
        guard let letter = Script.letter(char) else { return false }
        return hasClip(for: letter.spokenName)
    }
}
