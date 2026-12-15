import SwiftData
import SwiftUI

@MainActor
struct RecordingView: View {
    let question: Question

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: PracticeViewModel

    init(question: Question) {
        self.question = question
        _viewModel = State(initialValue: PracticeViewModel(question: question, recorder: AudioRecorder()))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                questionCard
                waveformSection
                statusRow
                primaryControls

                if viewModel.phase == .finished {
                    playbackSection
                }
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(question.partTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.requestPermissionIfNeeded()
        }
        .onDisappear {
            viewModel.teardown()
        }
        .alert(
            "提示",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if $0 == false { viewModel.errorMessage = nil } }
            )
        ) {
            Button("好", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.topic)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(question.text)
                .font(.title3.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private var waveformSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.phase == .finished ? "本次录音波形" : "实时电平")
                .font(.caption)
                .foregroundStyle(.secondary)

            WaveformView(
                levels: viewModel.phase == .finished ? viewModel.summaryLevels : viewModel.liveLevels,
                isActive: viewModel.phase == .recording
            )
            .frame(height: 120)
            .frame(maxWidth: .infinity)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    private var statusRow: some View {
        HStack(spacing: 12) {
            switch viewModel.phase {
            case .idle:
                Label("准备好后开始录音", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

            case .preparing:
                Label("准备时间 \(viewModel.remainingPreparation) 秒", systemImage: "timer")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.orange)

            case .recording:
                Label("\(format(viewModel.elapsed)) / 02:00", systemImage: "record.circle")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.red)

                if viewModel.isOvertime {
                    Text("已超时，可继续作答")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.15), in: Capsule())
                        .foregroundStyle(.red)
                }

            case .finished:
                Label("已录制 \(format(viewModel.recordedDuration))", systemImage: "checkmark.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var primaryControls: some View {
        VStack(spacing: 12) {
            switch viewModel.phase {
            case .idle:
                Button {
                    viewModel.start()
                } label: {
                    Label(
                        question.part == 2 ? "开始 30 秒准备" : "开始录音",
                        systemImage: "mic.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button {
                    viewModel.useSampleRecording()
                    saveSession()
                } label: {
                    Label("使用示例录音", systemImage: "waveform")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

            case .preparing:
                Button {
                    viewModel.skipPreparation()
                } label: {
                    Label("跳过准备，立即开始", systemImage: "forward.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

            case .recording:
                Button(role: .destructive) {
                    viewModel.stopRecording()
                    saveSession()
                } label: {
                    Label("结束录音", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

            case .finished:
                Button {
                    viewModel.discard()
                    viewModel.start()
                } label: {
                    Label("再练一次", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
        }
    }

    private var playbackSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button {
                    viewModel.playback.toggle()
                } label: {
                    Label(
                        viewModel.playback.isPlaying ? "暂停" : "回放",
                        systemImage: viewModel.playback.isPlaying ? "pause.fill" : "play.fill"
                    )
                }
                .buttonStyle(.bordered)

                Text("\(format(viewModel.playback.currentTime)) / \(format(viewModel.playback.duration))")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)

                Spacer()
            }

            Text("本阶段只验证录音、波形与回放。设备没有麦克风时可用「使用示例录音」走同一条流程。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func saveSession() {
        guard let url = viewModel.recordedURL else { return }

        let questionID = question.id
        let descriptor = FetchDescriptor<PracticeSession>(
            predicate: #Predicate<PracticeSession> { session in
                session.questionID == questionID
            }
        )
        let previousCount = (try? modelContext.fetchCount(descriptor)) ?? 0

        let session = PracticeSession(
            questionID: question.id,
            part: question.part,
            audioFileName: url.lastPathComponent,
            durationSeconds: viewModel.recordedDuration,
            attemptIndex: previousCount + 1,
            source: viewModel.recordedSource
        )
        modelContext.insert(session)
        try? modelContext.save()
    }

    private func format(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds > 0 else { return "00:00" }
        let total = Int(seconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
