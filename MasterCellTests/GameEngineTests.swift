import XCTest
@testable import MasterCell

final class GameEngineTests: XCTestCase {
    func testHexGridHas37Cells() {
        XCTAssertEqual(HexCoord.allInGrid().count, 37)
    }

    func testDeterministicDailySeed() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(SeededRNG.dailySeed(for: date), SeededRNG.dailySeed(for: date))
    }

    func testRelicStableCoreAddsStability() {
        let withRelic = GameEngine(seed: 1, relics: [.stableCore])
        let without = GameEngine(seed: 1, relics: [])
        XCTAssertGreaterThan(withRelic.stability, without.stability)
    }

    func testEnergyCellsCanMergeAtSameLevel() {
        let a = Cell(kind: .energy, level: 2)
        let b = Cell(kind: .energy, level: 2)
        XCTAssertTrue(a.canMerge(with: b))
        XCTAssertEqual(a.merged(with: b).level, 3)
    }

    func testWildMergesWithEnergy() {
        let wild = Cell(kind: .wild, level: 1)
        let energy = Cell(kind: .energy, level: 3)
        XCTAssertTrue(wild.canMerge(with: energy))
    }
}
