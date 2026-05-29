import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        Group {
            if progress.tutorialCompleted {
                NavigationStack {
                    HomeView()
                }
            } else {
                TutorialView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ProgressStore())
        .environmentObject(GameCenterService())
}
