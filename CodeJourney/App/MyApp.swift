import SwiftUI
import SwiftData

@main struct MyApp: App {
    /// Loaded once, when the app starts. Every screen reads it from the environment.
    @State private var content = ContentStore()
    /// Who is signed in. Created once, and shared with every screen.
    @State private var auth = AuthStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(content)
                .environment(auth)
        }
        .modelContainer(for: [SkillProgress.self, PathSelection.self, InterviewReady.self, GlossaryKnown.self])
    }
}
