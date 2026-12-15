import AVFoundation
import Foundation
import Observation

@MainActor
@Observable
final class AudioPlaybackController {
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var ticker: Task<Void, Never>?

    private(set) var isPlaying = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var duration: TimeInterval = 0

    func load(url: URL) {
        stop()
        guard let newPlayer = try? AVAudioPlayer(contentsOf: url) else { return }
        newPlayer.prepareToPlay()
        player = newPlayer
        duration = newPlayer.duration
        currentTime = 0
    }

    func toggle() {
        guard let player else { return }

        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTicker()
            return
        }

        try? AudioSessionManager.activateForPlayback()
        player.play()
        isPlaying = true
        startTicker()
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        stopTicker()
        AudioSessionManager.deactivate()
    }

    private func startTicker() {
        stopTicker()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard let self, let player = self.player else { return }
                self.currentTime = player.currentTime
                if !player.isPlaying {
                    self.isPlaying = false
                    self.currentTime = 0
                    self.stopTicker()
                }
            }
        }
    }

    private func stopTicker() {
        ticker?.cancel()
        ticker = nil
    }
}
