import Foundation

struct Biome: Identifiable, Codable, Sendable {
    let id: String
    let name: String
    let fragmentCost: Int
    let backgroundHex: String
    let accentHex: String

    static let all: [Biome] = [
        Biome(id: "nebula", name: "Nébuleuse", fragmentCost: 0, backgroundHex: "0D0D12", accentHex: "00E5FF"),
        Biome(id: "magma", name: "Magma", fragmentCost: 200, backgroundHex: "1A0A08", accentHex: "FF4D6D"),
        Biome(id: "aurora", name: "Aurore", fragmentCost: 350, backgroundHex: "081018", accentHex: "B388FF")
    ]

    static func byID(_ id: String) -> Biome {
        all.first { $0.id == id } ?? all[0]
    }
}
