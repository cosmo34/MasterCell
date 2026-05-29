import SwiftUI

@main
struct MasterCellApp: App {
    @StateObject private var progress = ProgressStore()
    @StateObject private var gameCenter = GameCenterService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .environmentObject(gameCenter)
                .preferredColorScheme(.dark)
                .onAppear { gameCenter.authenticate() }
        }
    }
}
