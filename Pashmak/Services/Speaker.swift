import AVFoundation
import SwiftUI
import PashmakKit

/// Plays the bundled clips made by scripts/generate_audio.py (Azure neural voices fa-IR Dilara and Farid).
/// Words alternate between the two voices; letter names keep to one. The voices are generated, not recorded:
/// store text and Settings say so. Where no clip is bundled the play buttons are hidden, because iOS has
/// no Persian system voice to fall back on.
@MainActor
final class Speaker: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let voices = ["dilara", "farid"]

    private var player: AVAudioPlayer?
    private var turn = 0
    private var playbackOwner: UUID?
    private var pending: ((Bool) -> Void)?
    private var generation: UUID?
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

    func say(_ text: String, owner: UUID? = nil, alternate: Bool? = nil) {
        playClip(text, owner: owner, alternate: alternate, completion: nil)
    }

    func stopClip(ownedBy owner: UUID? = nil) {
        // A disappearing reading must not cancel audio started by its successor.
        if let owner, playbackOwner != owner { return }
        playbackOwner = nil
        pending = nil
        generation = nil
        player?.delegate = nil
        player?.stop()
        player = nil
    }

    /// Only a completed clip unlocks an answer. A cancelled or interrupted
    /// playback never supplies a result to the next card.
    func playClip(_ text: String, owner: UUID? = nil, alternate: Bool? = nil,
                  completion: ((Bool) -> Void)?) {
        stopClip()
        if alternate == nil { turn += 1 }
        let reverse = alternate ?? (turn % 2 != 0)
        let order = reverse ? Array(Self.voices.reversed()) : Self.voices
        guard let voice = order.first(where: { available.contains(Self.clipName(voice: $0, text: text)) }),
              let url = Bundle.main.url(forResource: Self.clipName(voice: voice, text: text), withExtension: "mp3"),
              let next = try? AVAudioPlayer(contentsOf: url) else { completion?(false); return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        playbackOwner = owner
        player = next
        if let completion {
            pending = completion
            next.delegate = self
            let token = UUID()
            generation = token
            // An interruption may stop playback without a delegate callback.
            DispatchQueue.main.asyncAfter(deadline: .now() + next.duration + 3) { [weak self] in
                guard let self, self.generation == token else { return }
                self.completePlayback(false)
            }
        }
        if !next.play() { completePlayback(false) }
    }

    private func completePlayback(_ success: Bool) {
        let callback = pending
        stopClip()
        callback?(success)
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let identity = ObjectIdentifier(player)
        Task { @MainActor [weak self] in
            guard let self, let current = self.player, ObjectIdentifier(current) == identity else { return }
            self.completePlayback(flag)
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        audioPlayerDidFinishPlaying(player, successfully: false)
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
