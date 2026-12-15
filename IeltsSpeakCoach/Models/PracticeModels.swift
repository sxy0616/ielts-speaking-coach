import Foundation
import SwiftData

/// 一次口语作答记录。音频文件只存文件名，实际文件放在 Documents/Recordings/。
@Model
final class PracticeSession {
    @Attribute(.unique) var id: UUID
    var questionID: String
    var part: Int
    var createdAt: Date
    var audioFileName: String
    var durationSeconds: Double
    var transcript: String
    var attemptIndex: Int
    var source: String

    init(
        questionID: String,
        part: Int,
        audioFileName: String,
        durationSeconds: Double,
        transcript: String = "",
        attemptIndex: Int = 1,
        source: String = "local"
    ) {
        self.id = UUID()
        self.questionID = questionID
        self.part = part
        self.createdAt = .now
        self.audioFileName = audioFileName
        self.durationSeconds = durationSeconds
        self.transcript = transcript
        self.attemptIndex = attemptIndex
        self.source = source
    }
}

/// 三维评分。band 为 0–9 的参考分，仅用于纵向对比，不是雅思官方评分。
@Model
final class ScoreRecord {
    var sessionID: UUID
    var fluency: Double
    var lexical: Double
    var grammar: Double
    var fluencyReason: String
    var lexicalReason: String
    var grammarReason: String

    init(
        sessionID: UUID,
        fluency: Double,
        lexical: Double,
        grammar: Double,
        fluencyReason: String = "",
        lexicalReason: String = "",
        grammarReason: String = ""
    ) {
        self.sessionID = sessionID
        self.fluency = fluency
        self.lexical = lexical
        self.grammar = grammar
        self.fluencyReason = fluencyReason
        self.lexicalReason = lexicalReason
        self.grammarReason = grammarReason
    }
}

/// 逐句改写建议。
@Model
final class SuggestionItem {
    var sessionID: UUID
    var original: String
    var improved: String
    var reason: String
    var order: Int

    init(sessionID: UUID, original: String, improved: String, reason: String, order: Int) {
        self.sessionID = sessionID
        self.original = original
        self.improved = improved
        self.reason = reason
        self.order = order
    }
}

/// 高频错误标签。
@Model
final class ErrorTag {
    var sessionID: UUID
    var name: String

    init(sessionID: UUID, name: String) {
        self.sessionID = sessionID
        self.name = name
    }
}
