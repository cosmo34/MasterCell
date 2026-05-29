import Foundation

/// Moteur de règles pur, testable sans UI.
final class GameEngine: @unchecked Sendable {
    private(set) var cells: [HexCoord: Cell] = [:]
    private(set) var wave: Int = 1
    private(set) var score: Int = 0
    private(set) var waveScore: Int = 0
    private(set) var stability: Int = 100
    private(set) var relics: [RelicID]
    private(set) var rngSeed: UInt64
    private(set) var phase: GamePhase = .playing
    private(set) var specialCooldown: Int = 0
    private(set) var movesThisWave: Int = 0

    private var rng: SeededRNG
    private let effects: RelicEffects
    private var waveConfig: WaveConfig

    var phaseLabel: String {
        switch phase {
        case .playing: return "playing"
        case .waveComplete: return "waveComplete"
        case .victory: return "victory"
        case .defeated: return "defeated"
        }
    }

    init(seed: UInt64, relics: [RelicID] = [.stableCore]) {
        rngSeed = seed
        rng = SeededRNG(seed: seed)
        self.relics = relics
        effects = RelicEffects.from(relics: relics)
        stability = 100 + effects.stabilityBonus
        waveConfig = WaveConfig.forWave(1, relics: relics)
        bootstrapGrid()
    }

    // MARK: - Public API

    func cell(at coord: HexCoord) -> Cell? {
        cells[coord]
    }

    func validTargets(from source: HexCoord) -> [HexCoord] {
        guard phase == .playing, let sourceCell = cells[source], sourceCell.isMovable else { return [] }
        return source.neighbors().filter { target in
            guard HexCoord.allInGrid().contains(target) else { return false }
            guard let dest = cells[target] else { return true }
            return sourceCell.canMerge(with: dest)
        }
    }

    func applyMove(from: HexCoord, to: HexCoord) -> MoveResult? {
        guard phase == .playing else { return nil }
        guard validTargets(from: from).contains(to) else { return nil }
        guard let moving = cells[from] else { return nil }

        var gained = 0
        var chains = 0
        var parasitesCleared = 0
        var stabilityDelta = 0

        if let target = cells[to] {
            let merged = moving.merged(with: target)
            cells[to] = merged
            cells.removeValue(forKey: from)
            gained = Int(Double(merged.scoreValue + target.scoreValue) * effects.scoreMultiplier)
            chains = triggerChain(from: to, level: merged.level)
            stabilityDelta = 2
        } else {
            cells[to] = moving
            cells.removeValue(forKey: from)
            stabilityDelta = -1
        }

        score += gained
        waveScore += gained
        stability = min(100 + effects.stabilityBonus, stability + stabilityDelta)
        movesThisWave += 1
        if specialCooldown > 0 { specialCooldown -= 1 }

        parasitesCleared += clearAdjacentParasites(around: to)

        let result = MoveResult(
            scoreGained: gained,
            chainReactions: chains,
            parasitesCleared: parasitesCleared,
            stabilityDelta: stabilityDelta
        )

        evaluateStateAfterMove()
        return result
    }

    func useSpecialAbility() -> Bool {
        guard phase == .playing, specialCooldown == 0 else { return false }
        let energyCoords = cells.filter { $0.value.kind == .energy }.map(\.key)
        guard let coord = rng.pick(from: energyCoords) else { return false }
        cells[coord] = Cell(kind: .energy, level: min((cells[coord]?.level ?? 1) + 1, Cell.maxEnergyLevel))
        specialCooldown = 4
        score += 25
        waveScore += 25
        evaluateStateAfterMove()
        return true
    }

    func advanceWave() {
        guard phase == .waveComplete else { return }
        if wave >= 10 {
            phase = .victory
            return
        }
        wave += 1
        waveScore = 0
        movesThisWave = 0
        waveConfig = WaveConfig.forWave(wave, relics: relics)
        spawnWaveContent()
        phase = .playing
        evaluateStateAfterMove()
    }

    func currentWaveConfig() -> WaveConfig { waveConfig }

    func parasitesRemaining() -> Int {
        cells.values.filter { $0.kind == .parasite }.count
    }

    // MARK: - Bootstrap

    private func bootstrapGrid() {
        cells.removeAll()
        let coords = HexCoord.allInGrid()
        for coord in coords {
            if rng.nextBool(chancePercent: 35) {
                let level = 1 + rng.nextInt(upperBound: 3)
                cells[coord] = Cell(kind: .energy, level: level)
            }
        }
        if effects.startsWithWild, let wildCoord = rng.pick(from: coords) {
            cells[wildCoord] = Cell(kind: .wild, level: 1)
        }
        spawnWaveContent()
        phase = .playing
    }

    private func spawnWaveContent() {
        let empty = HexCoord.allInGrid().filter { cells[$0] == nil }
        var pool = empty

        for _ in 0..<waveConfig.spawnEnergyCount {
            guard let coord = rng.pick(from: pool) else { break }
            cells[coord] = Cell(kind: .energy, level: 1 + rng.nextInt(upperBound: 2))
            pool.removeAll { $0 == coord }
        }

        var parasiteBudget = waveConfig.parasiteCount
        if waveConfig.isBossWave { parasiteBudget += 2 }

        for _ in 0..<parasiteBudget {
            guard let coord = rng.pick(from: pool) else { break }
            cells[coord] = Cell(kind: .parasite, level: 1)
            pool.removeAll { $0 == coord }
        }

        if waveConfig.isBossWave, let coord = rng.pick(from: pool) {
            cells[coord] = Cell(kind: .blocker, level: 1)
        }
    }

    // MARK: - Chain & parasites

    @discardableResult
    private func triggerChain(from origin: HexCoord, level: Int) -> Int {
        var count = 0
        let radius = 1 + effects.chainRadiusBonus
        for coord in hexesWithin(origin: origin, radius: radius) where coord != origin {
            guard var cell = cells[coord], cell.kind == .energy else { continue }
            let before = cell.level
            cell.level = min(cell.level + 1, Cell.maxEnergyLevel)
            if cell.level != before {
                cells[coord] = cell
                count += 1
            }
        }
        return count
    }

    private func clearAdjacentParasites(around coord: HexCoord) -> Int {
        var cleared = 0
        for neighbor in coord.neighbors() {
            guard cells[neighbor]?.kind == .parasite else { continue }
            cells.removeValue(forKey: neighbor)
            cleared += 1
            score += 20
            waveScore += 20
        }
        return cleared
    }

    private func hexesWithin(origin: HexCoord, radius: Int) -> [HexCoord] {
        HexCoord.allInGrid().filter { origin.distance(to: $0) <= radius }
    }

    // MARK: - State evaluation

    private func evaluateStateAfterMove() {
        if stability <= 0 {
            phase = .defeated(reason: .stabilityDepleted)
            return
        }

        let targetMet = waveScore >= waveConfig.scoreTarget
        let parasitesGone = parasitesRemaining() == 0 && waveConfig.parasiteCount > 0

        if targetMet || parasitesGone {
            phase = .waveComplete
            return
        }

        if !hasValidMoves() && emptyCells().isEmpty {
            phase = .defeated(reason: .gridLocked)
        }
    }

    private func hasValidMoves() -> Bool {
        for (coord, cell) in cells where cell.isMovable {
            if !validTargets(from: coord).isEmpty { return true }
        }
        return false
    }

    private func emptyCells() -> [HexCoord] {
        HexCoord.allInGrid().filter { cells[$0] == nil }
    }
}
