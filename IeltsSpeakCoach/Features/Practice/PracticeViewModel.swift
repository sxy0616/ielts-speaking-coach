import Foundation
import Observation

@MainActor
@Observable
final class PracticeViewModel {
    enum Phase: Equatable {
        case idle
        case preparing
        case recording
        case finished
    }

    let question: Question
    let playback = AudioPlaybackController()

    private(set) var phase: Phase = .idle
    private(set) var remainingPreparation = 30
    private(set) var elapsed: TimeInterval = 0
    private(set) var liveLevels: [Float] = []
    private(set) var summaryLevels: [Float] = []
    private(set) var recordedDuration: TimeInterval = 0
    private(set) var recordedURL: URL?
    private(set) var recordedSource = "device"
    private(set) var isOvertime = false
    var errorMessage: String?

    @ObservationIgnored private let recorder: AudioCapturing
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var phaseStartedAt: Date?
    @ObservationIgnored private var allLevels: [Float] = []

    private let preparationSeconds = 30
    private let answerSeconds: TimeInterval = 120
    private let displayBarCount = 120

    init(question: Question, recorder: AudioCapturing) {
        self.question = question
        self.recorder = recorder
    }

    func requestPermissionIfNeeded() async {
        let granted = await AudioSessionManager.requestPermission()
        if !granted {
            errorMessage = "需要麦克风权限才能录音，请到「设置 > 隐私与安全性 > 麦克风」中允许访问。"
        }
    }

    func start() {
        guard phase == .idle || phase == .finished else { return }
        playback.stop()
        if question.part == 2 {
            beginPreparation()
        } else {
            startRecording()
        }
    }

    func skipPreparation() {
        guard phase == .preparing else { return }
        startRecording()
    }

    func stopRecording() {
        ticker?.cancel()
        ticker = nil
        recorder.levelHandler = nil

        guard let output = recorder.stop() else {
            phase = .idle
            return
        }

        recordedURL = output.url
        recordedDuration = output.duration
        elapsed = output.duration
        summaryLevels = AudioFileAnalyzer.downsample(allLevels, to: displayBarCount)
        liveLevels = summaryLevels
        playback.load(url: output.url)
        phase = .finished
        phaseStartedAt = nil
    }

    func discard() {
        ticker?.cancel()
        ticker = nil
        playback.stop()
        recorder.cancel()
        resetBuffers()
        phase = .idle
        phaseStartedAt = nil
    }

    /// 页面退出时调用：中断录音、停止回放、取消计时任务。
    func teardown() {
        ticker?.cancel()
        ticker = nil
        recorder.levelHandler = nil

        if phase == .recording {
            recorder.cancel()
        }
        playback.stop()
    }

    private func beginPreparation() {
        resetBuffers()
        remainingPreparation = preparationSeconds
        phase = .preparing
        phaseStartedAt = .now
        startTicker()
    }

    private func startRecording() {
        ticker?.cancel()
        ticker = nil
        resetBuffers()

        let url = RecordingStorage.newFileURL()
        recorder.levelHandler = { [weak self] level in
            self?.append(level: level)
        }

        do {
            try recorder.start(to: url)
            phase = .recording
            phaseStartedAt = .now
            startTicker()
        } catch {
            recorder.levelHandler = nil
            errorMessage = error.localizedDescription
            phase = .idle
            phaseStartedAt = nil
        }
    }

    private func resetBuffers() {
        allLevels.removeAll()
        liveLevels = []
        summaryLevels = []
        elapsed = 0
        isOvertime = false
        recordedDuration = 0
        recordedURL = nil
        recordedSource = "device"
    }

    private func append(level: Float) {
        allLevels.append(level)
        if allLevels.count <= displayBarCount {
            liveLevels = allLevels
        } else {
            liveLevels = Array(allLevels.suffix(displayBarCount))
        }
    }

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard let self else { return }
                self.tick()
            }
        }
    }

    private func tick() {
        guard let phaseStartedAt else { return }
        let elapsedInPhase = Date.now.timeIntervalSince(phaseStartedAt)

        switch phase {
        case .preparing:
            let remaining = preparationSeconds - Int(elapsedInPhase)
            remainingPreparation = max(remaining, 0)
            if remaining <= 0 {
                startRecording()
            }
        case .recording:
            elapsed = elapsedInPhase
            if elapsed >= answerSeconds {
                isOvertime = true
            }
        case .idle, .finished:
            break
        }
    }

    /// 无麦克风环境下的降级通道：把内置示例音频拷进录音目录，走与真实录音一致的展示与落库流程。
    func useSampleRecording() {
        guard phase == .idle || phase == .finished else { return }

        ticker?.cancel()
        ticker = nil
        playback.stop()
        resetBuffers()

        guard let bundleURL = Bundle.main.url(forResource: "SampleAnswer", withExtension: "m4a") else {
            errorMessage = "示例音频缺失，请检查 SampleAnswer.m4a 是否已加入 App 资源。"
            return
        }

        let destination = RecordingStorage.newFileURL(extension: "m4a")
        do {
            try FileManager.default.copyItem(at: bundleURL, to: destination)
        } catch {
            errorMessage = "示例音频载入失败：\(error.localizedDescription)"
            return
        }

        let analysis = AudioFileAnalyzer.analyze(url: destination, buckets: displayBarCount)
        liveLevels = analysis.levels
        summaryLevels = analysis.levels
        recordedURL = destination
        recordedDuration = analysis.duration
        elapsed = analysis.duration
        recordedSource = "sample"
        playback.load(url: destination)
        phase = .finished
        phaseStartedAt = nil
    }
}
