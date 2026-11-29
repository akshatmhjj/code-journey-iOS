import SwiftUI
import SwiftData

/// The app's root: five tabs along the bottom, one area per tab.
/// Symbols follow the Ascent spec (section 2.5).
struct MainTabView: View {
    @Environment(AuthStore.self) private var auth
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            Tab("Today", systemImage: "sun.horizon") {
                TodayScreen()
            }

            Tab("Explore", systemImage: "safari") {
                ExploreScreen()
            }

            Tab("Path", systemImage: "figure.hiking") {
                PathScreen()
            }

            Tab("Tools", systemImage: "square.grid.2x2") {
                ToolsScreen()
            }

            Tab("You", systemImage: "person.crop.circle") {
                SettingsScreen()
            }
        }
        .tint(CJColor.accent)
        // Runs at launch and whenever someone signs in, to pull their path and progress down.
        .task(id: auth.userID) {
            await SyncService.reconcile(context: modelContext)
        }
    }
}

#Preview {
    MainTabView()
        .environment(ContentStore())
        .environment(AuthStore())
}
