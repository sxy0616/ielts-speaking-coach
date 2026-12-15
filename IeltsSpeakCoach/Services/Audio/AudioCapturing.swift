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
            return "这台设备没有可用的麦克风输入。可以先点下方的「使用示例录音」，走完整流程。"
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
