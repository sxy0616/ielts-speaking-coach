import AVFoundation
import Foundation

@MainActor
final class AudioRecorder: AudioCapturing {
    private let engine = AVAudioEngine()
    private var audioFile: AVAudioFile?
    private var fileURL: URL?
    private var startedAt: Date?

    var levelHandler: ((Float) -> Void)?
    private(set) var isRecording = false

    func start(to url: URL) throws {
        guard !isRecording else { return }
        try AudioSessionManager.activateForRecording()

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            AudioSessionManager.deactivate()
            throw AudioCaptureError.inputUnavailable
        }

        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        audioFile = file
        fileURL = url

        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            try? file.write(from: buffer)
            let level = AudioLevelCalculator.normalizedRMS(of: buffer)
            Task { @MainActor in
                self?.levelHandler?(level)
            }
        }

        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            audioFile = nil
            fileURL = nil
            AudioSessionManager.deactivate()
            throw AudioCaptureError.startFailed(error.localizedDescription)
        }

        startedAt = .now
        isRecording = true
    }

    func stop() -> RecordingOutput? {
        guard isRecording, let url = fileURL else { return nil }
        isRecording = false

        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        audioFile = nil

        let duration = startedAt.map { Date.now.timeIntervalSince($0) } ?? 0
        startedAt = nil
        fileURL = nil
        AudioSessionManager.deactivate()

        return RecordingOutput(url: url, duration: duration)
    }

    func cancel() {
        if let output = stop() {
            try? FileManager.default.removeItem(at: output.url)
        }
    }
}
