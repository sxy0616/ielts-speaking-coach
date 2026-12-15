import SwiftData
import SwiftUI

@main
struct IeltsSpeakCoachApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            PracticeSession.self,
            ScoreRecord.self,
            SuggestionItem.self,
            ErrorTag.self
        ])
    }
}
