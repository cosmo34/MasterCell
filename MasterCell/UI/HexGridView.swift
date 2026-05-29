import SwiftUI

struct HexGridView: View {
    let cells: [HexCoord: Cell]
    let selected: HexCoord?
    let validTargets: [HexCoord]
    let accent: Color
    let onTap: (HexCoord) -> Void

    private let hexSize: CGFloat = 38

    var body: some View {
        GeometryReader { geo in
            let layout = hexLayout(in: geo.size)
            ZStack {
                ForEach(HexCoord.allInGrid(), id: \.self) { coord in
                    let point = layout.position(for: coord)
                    hexSlot(at: coord, point: point)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(0.9, contentMode: .fit)
    }

    @ViewBuilder
    private func hexSlot(at coord: HexCoord, point: CGPoint) -> some View {
        let isSelected = selected == coord
        let isTarget = validTargets.contains(coord)
        let cell = cells[coord]

        Button {
            onTap(coord)
        } label: {
            ZStack {
                HexagonShape()
                    .fill(Color.white.opacity(cell == nil ? 0.04 : 0.08))
                    .overlay(
                        HexagonShape()
                            .stroke(
                                isSelected ? accent : (isTarget ? accent.opacity(0.6) : Color.white.opacity(0.12)),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .frame(width: hexSize, height: hexSize)

                if let cell {
                    CellBadgeView(cell: cell)
                }
            }
        }
        .buttonStyle(.plain)
        .position(point)
    }

    private func hexLayout(in size: CGSize) -> HexLayout {
        HexLayout(size: size, hexSize: hexSize)
    }
}

struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 6
            let point = CGPoint(
                x: center.x + radius * cos(angle),
                y: center.y + radius * sin(angle)
            )
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

struct HexLayout {
    let size: CGSize
    let hexSize: CGFloat

    func position(for coord: HexCoord) -> CGPoint {
        let x = CGFloat(coord.q) * hexSize * 0.92
        let y = CGFloat(coord.r) * hexSize * 0.8 + CGFloat(coord.q) * hexSize * 0.46
        let offsetX = size.width / 2
        let offsetY = size.height / 2
        return CGPoint(x: offsetX + x, y: offsetY + y)
    }
}

struct CellBadgeView: View {
    let cell: Cell

    var body: some View {
        ZStack {
            HexagonShape()
                .fill(MasterCellTheme.cellColor(kind: cell.kind, level: cell.level).opacity(0.85))
                .frame(width: 30, height: 30)
            if cell.kind == .energy || cell.kind == .wild {
                Text(cell.kind == .wild ? "W" : "\(cell.level)")
                    .font(.caption.bold())
                    .foregroundStyle(.black.opacity(0.85))
            } else if cell.kind == .parasite {
                Image(systemName: "ladybug.fill")
                    .font(.caption2)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: "cube.fill")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }
}
