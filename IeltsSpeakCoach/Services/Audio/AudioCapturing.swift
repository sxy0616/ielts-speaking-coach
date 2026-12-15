import Foundation

struct RecordingOutput {
    let url: URL
    let duration: TimeInterval
}

enum AudioCaptureError: LocalizedError {
    case inputUnavailable
    case startFailed(String)

    var errorDescription: String? {
        switch self {
        case .inputUnavailable:
            return "没有检测到可用的麦克风输入，请检查模拟器的音频输入设置。"
        case .startFailed(let message):
            return "录音启动失败：\(message)"
        }
    }
}

@MainActor
protocol AudioCapturing: AnyObject {
    var isRecording: Bool { get }
    var levelHandler: ((Float) -> Void)? { get set }

    func start(to url: URL) throws
    func stop() -> RecordingOutput?
    func cancel()
}
