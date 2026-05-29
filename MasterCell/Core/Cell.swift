import Foundation

struct Cell: Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case energy
        case parasite
        case blocker
        case wild
    }

    var kind: Kind
    var level: Int

    static let maxEnergyLevel = 5

    init(kind: Kind, level: Int = 1) {
        self.kind = kind
        self.level = max(1, level)
    }

    var isMovable: Bool {
        kind != .blocker
    }

    func canMerge(with other: Cell) -> Bool {
        switch (kind, other.kind) {
        case (.blocker, _), (_, .blocker):
            return false
        case (.wild, .energy), (.energy, .wild):
            return true
        case (.energy, .energy):
            return level == other.level && level < Self.maxEnergyLevel
        default:
            return false
        }
    }

    func merged(with other: Cell) -> Cell {
        switch (kind, other.kind) {
        case (.wild, .energy), (.energy, .wild):
            return Cell(kind: .energy, level: min(other.level + 1, Self.maxEnergyLevel))
        case (.energy, .energy):
            return Cell(kind: .energy, level: min(level + 1, Self.maxEnergyLevel))
        default:
            return self
        }
    }

    var scoreValue: Int {
        switch kind {
        case .energy: return level * level * 10
        case .parasite: return 5
        case .wild: return 15
        case .blocker: return 0
        }
    }
}
