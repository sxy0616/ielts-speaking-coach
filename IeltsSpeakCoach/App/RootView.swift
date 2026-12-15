import SwiftUI

struct RootView: View {
    enum Tab: Hashable {
        case practice
        case report
        case settings
    }

    @State private var selection: Tab = .practice

    var body: some View {
        TabView(selection: $selection) {
            PracticeHomeView()
                .tabItem {
                    Label("练习", systemImage: "mic.circle")
                }
                .tag(Tab.practice)

            ReportPlaceholderView()
                .tabItem {
                    Label("报告", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(Tab.report)

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
                .tag(Tab.settings)
        }
    }
}

#Preview {
    RootView()
}
