import Foundation

/// Coordonnées axiales (q, r) pour une grille hexagonale.
struct HexCoord: Hashable, Codable, Sendable {
    let q: Int
    let r: Int

    static let directions: [(dq: Int, dr: Int)] = [
        (1, 0), (1, -1), (0, -1), (-1, 0), (-1, 1), (0, 1)
    ]

    static let gridRadius = 3

    func neighbors() -> [HexCoord] {
        Self.directions.map { HexCoord(q: q + $0.dq, r: r + $0.dr) }
    }

    func distance(to other: HexCoord) -> Int {
        let dq = abs(q - other.q)
        let dr = abs(r - other.r)
        let ds = abs((q + r) - (other.q + other.r))
        return max(dq, dr, ds)
    }

    static func allInGrid() -> [HexCoord] {
        var coords: [HexCoord] = []
        for q in -gridRadius...gridRadius {
            let r1 = max(-gridRadius, -q - gridRadius)
            let r2 = min(gridRadius, -q + gridRadius)
            for r in r1...r2 {
                coords.append(HexCoord(q: q, r: r))
            }
        }
        return coords
    }

    /// Position normalisée pour l'affichage (0…1 dans la bounding box).
    var displayPosition: (x: Double, y: Double) {
        let x = Double(q) + Double(r) * 0.5
        let y = Double(r) * (sqrt(3) / 2)
        let size = Double(Self.gridRadius) * 2
        return ((x + size) / (size * 2), (y + size) / (size * 2))
    }
}
