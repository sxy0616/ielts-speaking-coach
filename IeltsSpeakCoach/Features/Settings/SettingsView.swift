import SwiftData
import SwiftUI

struct SettingsView: View {
    @Query private var sessions: [PracticeSession]
    @State private var useOfflineSample = false

    var body: some View {
        NavigationStack {
            Form {
                Section("AI 后端") {
                    Toggle("使用离线示例数据", isOn: $useOfflineSample)
                        .disabled(true)
                    Text("阶段 3 接入云端模型后开放，用于演示时断网降级。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("数据") {
                    LabeledContent("练习记录", value: "\(sessions.count) 条")
                }
            }
            .navigationTitle("设置")
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: PracticeSession.self, inMemory: true)
}
