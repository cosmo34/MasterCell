import Foundation

enum RelicID: String, Codable, CaseIterable, Sendable, Identifiable {
    case stableCore
    case chainAmplifier
    case parasiteRepellent
    case wildSeed
    case scoreBooster

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .stableCore: return "Noyau stable"
        case .chainAmplifier: return "Amplificateur"
        case .parasiteRepellent: return "Répulsif"
        case .wildSeed: return "Graine sauvage"
        case .scoreBooster: return "Multiplicateur"
        }
    }

    var description: String {
        switch self {
        case .stableCore: return "+20 stabilité au départ"
        case .chainAmplifier: return "Les ondes fusion touchent +1 case"
        case .parasiteRepellent: return "−30 % de parasites par vague"
        case .wildSeed: return "1 cellule sauvage au départ"
        case .scoreBooster: return "+15 % de score sur les fusions"
        }
    }

    var fragmentCost: Int {
        switch self {
        case .stableCore: return 0
        case .chainAmplifier: return 120
        case .parasiteRepellent: return 80
        case .wildSeed: return 60
        case .scoreBooster: return 100
        }
    }
}

struct RelicEffects: Sendable {
    var stabilityBonus: Int = 0
    var chainRadiusBonus: Int = 0
    var parasiteSpawnMultiplier: Double = 1
    var startsWithWild: Bool = false
    var scoreMultiplier: Double = 1

    static func from(relics: [RelicID]) -> RelicEffects {
        var effects = RelicEffects()
        for relic in relics {
            switch relic {
            case .stableCore:
                effects.stabilityBonus += 20
            case .chainAmplifier:
                effects.chainRadiusBonus += 1
            case .parasiteRepellent:
                effects.parasiteSpawnMultiplier *= 0.7
            case .wildSeed:
                effects.startsWithWild = true
            case .scoreBooster:
                effects.scoreMultiplier *= 1.15
            }
        }
        return effects
    }
}
