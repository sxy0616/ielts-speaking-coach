import AVFoundation
import Foundation

struct AudioFileAnalysis {
    let duration: TimeInterval
    let levels: [Float]
}

enum AudioFileAnalyzer {
    /// 离线读取音频文件，返回时长与用于绘制的 0–1 电平序列。
    static func analyze(url: URL, buckets: Int = 120) -> AudioFileAnalysis {
        guard let file = try? AVAudioFile(forReading: url) else {
            return AudioFileAnalysis(duration: 0, levels: [])
        }

        let format = file.processingFormat
        let frameLength = AVAudioFrameCount(file.length)
        guard
            frameLength > 0,
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameLength),
            (try? file.read(into: buffer)) != nil
        else {
            return AudioFileAnalysis(duration: 0, levels: [])
        }

        let duration = Double(buffer.frameLength) / format.sampleRate
        guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else {
            return AudioFileAnalysis(duration: duration, levels: [])
        }

        let frames = Int(buffer.frameLength)
        let windowSize = max(frames / max(buckets * 4, 1), 256)

        var windowLevels: [Float] = []
        var start = 0
        while start < frames {
            let end = min(start + windowSize, frames)
            var sum: Float = 0
            for index in start..<end {
                let sample = samples[index]
                sum += sample * sample
            }
            let rms = sqrt(sum / Float(end - start))
            let decibels = 20 * log10(max(rms, 0.000_000_1))
            windowLevels.append(min(max((decibels + 50) / 50, 0), 1))
            start = end
        }

        return AudioFileAnalysis(duration: duration, levels: downsample(windowLevels, to: buckets))
    }

    /// 按桶取最大值降采样，保留瞬态峰值。
    static func downsample(_ values: [Float], to count: Int) -> [Float] {
        guard count > 0 else { return [] }
        guard values.count > count else { return values }

        let bucketSize = Double(values.count) / Double(count)
        return (0..<count).map { index in
            let start = Int(Double(index) * bucketSize)
            let end = min(Int(Double(index + 1) * bucketSize), values.count)
            guard start < end else {
                return values[min(start, values.count - 1)]
            }
            return values[start..<end].max() ?? 0
        }
    }
}
