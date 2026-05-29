import Foundation

enum GamePhase: Equatable, Sendable {
    case playing
    case waveComplete
    case victory
    case defeated(reason: DefeatReason)
}

enum DefeatReason: String, Sendable {
    case gridLocked
    case stabilityDepleted
}

struct MoveResult: Equatable, Sendable {
    let scoreGained: Int
    let chainReactions: Int
    let parasitesCleared: Int
    let stabilityDelta: Int
}

struct GameSnapshot: Codable, Sendable {
    var cells: [HexCoord: Cell]
    var wave: Int
    var score: Int
    var waveScore: Int
    var stability: Int
    var relics: [RelicID]
    var rngSeed: UInt64
    var phase: String
    var specialCooldown: Int
    var movesThisWave: Int

    init(from engine: GameEngine) {
        cells = engine.cells
        wave = engine.wave
        score = engine.score
        waveScore = engine.waveScore
        stability = engine.stability
        relics = engine.relics
        rngSeed = engine.rngSeed
        phase = engine.phaseLabel
        specialCooldown = engine.specialCooldown
        movesThisWave = engine.movesThisWave
    }
}
