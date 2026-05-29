import GameKit

@MainActor
final class GameCenterService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var localPlayerName: String?

    static let leaderboardID = "com.mastercell.leaderboard.classic"

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] _, error in
            Task { @MainActor in
                guard error == nil else { return }
                self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
                self?.localPlayerName = GKLocalPlayer.local.displayName
            }
        }
    }

    func submitScore(_ score: Int) {
        guard isAuthenticated else { return }
        GKLeaderboard.submitScore(
            score,
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: [Self.leaderboardID]
        ) { _ in }
    }

    func showLeaderboard(from viewController: UIViewController?) {
        guard isAuthenticated, let viewController else { return }
        let gcVC = GKGameCenterViewController(leaderboardID: Self.leaderboardID, playerScope: .global, timeScope: .allTime)
        gcVC.gameCenterDelegate = GameCenterDelegate.shared
        viewController.present(gcVC, animated: true)
    }
}

private final class GameCenterDelegate: NSObject, GKGameCenterControllerDelegate {
    static let shared = GameCenterDelegate()

    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}
