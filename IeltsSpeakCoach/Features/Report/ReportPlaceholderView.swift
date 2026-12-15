import SwiftUI

struct ReportPlaceholderView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "报告将在阶段 4 接入",
                systemImage: "chart.line.uptrend.xyaxis",
                description: Text("累计练习次数、三维分数趋势与高频错误标签。")
            )
            .navigationTitle("报告")
        }
    }
}

#Preview {
    ReportPlaceholderView()
}
