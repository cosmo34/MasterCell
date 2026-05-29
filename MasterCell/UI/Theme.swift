import SwiftUI

enum MasterCellTheme {
    static func background(for biome: Biome) -> Color {
        Color(hex: biome.backgroundHex)
    }

    static func accent(for biome: Biome) -> Color {
        Color(hex: biome.accentHex)
    }

    static func cellColor(kind: Cell.Kind, level: Int) -> Color {
        switch kind {
        case .energy:
            switch level {
            case 1: return Color(hex: "00E5FF")
            case 2: return Color(hex: "00B4D8")
            case 3: return Color(hex: "B388FF")
            case 4: return Color(hex: "FF4D6D")
            default: return Color(hex: "FFD60A")
            }
        case .parasite: return Color(hex: "FF2D55")
        case .blocker: return Color(hex: "6C6C80")
        case .wild: return Color(hex: "69F0AE")
        }
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
