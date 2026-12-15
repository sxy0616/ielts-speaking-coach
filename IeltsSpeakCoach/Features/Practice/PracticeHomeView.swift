import SwiftData
import SwiftUI

struct PracticeHomeView: View {
    @Query(sort: \PracticeSession.createdAt, order: .reverse) private var sessions: [PracticeSession]

    var body: some View {
        NavigationStack {
            List {
                if let suggested = QuestionBank.suggestedToday {
                    Section("今日建议") {
                        QuestionRow(question: suggested)
                    }
                }

                if QuestionBank.all.isEmpty {
                    Section {
                        Text("题库加载失败，请检查 Questions.json 是否已加入 App 资源。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ForEach([1, 2, 3], id: \.self) { part in
                        Section("Part \(part)") {
                            ForEach(QuestionBank.questions(part: part)) { question in
                                QuestionRow(question: question)
                            }
                        }
                    }
                }

                if !sessions.isEmpty {
                    Section("最近记录") {
                        ForEach(Array(sessions.prefix(5))) { session in
                            RecentSessionRow(session: session)
                        }
                    }
                }
            }
            .navigationTitle("口语跟练")
        }
    }
}

private struct QuestionRow: View {
    let question: Question

    var body: some View {
        NavigationLink {
            RecordingView(question: question)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(question.text)
                    .font(.body)
                    .lineLimit(2)
                Text(question.topic)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct RecentSessionRow: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(questionTitle)
                .font(.body)
                .lineLimit(1)
            Text("Part \(session.part) · 第 \(session.attemptIndex) 次 · \(durationText)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var questionTitle: String {
        QuestionBank.all.first { $0.id == session.questionID }?.text ?? session.questionID
    }

    private var durationText: String {
        let total = Int(session.durationSeconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

#Preview {
    PracticeHomeView()
        .modelContainer(for: PracticeSession.self, inMemory: true)
}
