import Foundation

/// Générateur déterministe (LCG) pour parties rejouables et Daily Challenge.
struct SeededRNG: Sendable {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0xDEAD_BEEF : seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_446_525_345_073_709_571
        return state
    }

    mutating func nextInt(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }
        return Int(next() % UInt64(upperBound))
    }

    mutating func nextBool(chancePercent: Int) -> Bool {
        nextInt(upperBound: 100) < chancePercent
    }

    mutating func pick<T>(from array: [T]) -> T? {
        guard !array.isEmpty else { return nil }
        return array[nextInt(upperBound: array.count)]
    }
}

extension SeededRNG {
    static func dailySeed(for date: Date = .now) -> UInt64 {
        let calendar = Calendar.current
        let y = UInt64(calendar.component(.year, from: date))
        let m = UInt64(calendar.component(.month, from: date))
        let d = UInt64(calendar.component(.day, from: date))
        return y &* 10_000 &+ m &* 100 &+ d
    }
}
