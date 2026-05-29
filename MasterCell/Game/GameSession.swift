import Foundation
import Combine

enum RunMode: String, Sendable {
    case classic
    case daily
}

@MainActor
final class GameSession: ObservableObject {
    @Published private(set) var engine: GameEngine
    @Published private(set) var lastMove: MoveResult?
    @Published private(set) var selectedCoord: HexCoord?
    @Published var runMode: RunMode

    let biomeID: String

    init(mode: RunMode = .classic, relics: [RelicID] = [.stableCore], biomeID: String = "nebula") {
        runMode = mode
        self.biomeID = biomeID
        let seed: UInt64 = mode == .daily ? SeededRNG.dailySeed() : UInt64.random(in: 1...UInt64.max)
        engine = GameEngine(seed: seed, relics: relics)
    }

    func select(_ coord: HexCoord) {
        guard case .playing = engine.phase else { return }
        if let selected = selectedCoord {
            if selected == coord {
                selectedCoord = nil
                return
            }
            if engine.validTargets(from: selected).contains(coord) {
                lastMove = engine.applyMove(from: selected, to: coord)
                selectedCoord = nil
                notifyChange()
                return
            }
        }
        if engine.cell(at: coord)?.isMovable == true {
            selectedCoord = coord
            notifyChange()
        }
    }

    func useSpecial() {
        guard engine.useSpecialAbility() else { return }
        lastMove = MoveResult(scoreGained: 25, chainReactions: 0, parasitesCleared: 0, stabilityDelta: 0)
        notifyChange()
    }

    func advanceWave() {
        engine.advanceWave()
        selectedCoord = nil
        notifyChange()
    }

    private func notifyChange() {
        objectWillChange.send()
    }

    func validTargetsForSelection() -> [HexCoord] {
        guard let selected = selectedCoord else { return [] }
        return engine.validTargets(from: selected)
    }

    var fragmentsEarned: Int {
        max(1, engine.score / 40)
    }
}
