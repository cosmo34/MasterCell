import Foundation

struct WaveConfig: Sendable {
    let waveNumber: Int
    let scoreTarget: Int
    let parasiteCount: Int
    let spawnEnergyCount: Int

    static func forWave(_ wave: Int, relics: [RelicID]) -> WaveConfig {
        let effects = RelicEffects.from(relics: relics)
        let parasites = max(0, Int(Double(1 + wave / 2) * effects.parasiteSpawnMultiplier))
        return WaveConfig(
            waveNumber: wave,
            scoreTarget: 80 + wave * 45,
            parasiteCount: parasites,
            spawnEnergyCount: 2 + min(wave, 4)
        )
    }

    var isBossWave: Bool { waveNumber % 5 == 0 }
}
