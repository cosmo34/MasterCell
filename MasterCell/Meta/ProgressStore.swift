import Foundation

@MainActor
final class ProgressStore: ObservableObject {
    @Published var fragments: Int
    @Published var bestScore: Int
    @Published var unlockedRelics: Set<RelicID>
    @Published var unlockedBiomes: Set<String>
    @Published var selectedRelics: [RelicID]
    @Published var selectedBiomeID: String
    @Published var tutorialCompleted: Bool

    private let defaults: UserDefaults
    private enum Keys {
        static let fragments = "mc.fragments"
        static let bestScore = "mc.bestScore"
        static let relics = "mc.unlockedRelics"
        static let biomes = "mc.unlockedBiomes"
        static let selectedRelics = "mc.selectedRelics"
        static let biome = "mc.selectedBiome"
        static let tutorial = "mc.tutorialDone"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        fragments = defaults.integer(forKey: Keys.fragments)
        bestScore = defaults.integer(forKey: Keys.bestScore)

        var relics = Set((defaults.stringArray(forKey: Keys.relics) ?? [RelicID.stableCore.rawValue])
            .compactMap(RelicID.init(rawValue:)))
        relics.insert(.stableCore)
        unlockedRelics = relics

        var biomes = Set(defaults.stringArray(forKey: Keys.biomes) ?? ["nebula"])
        biomes.insert("nebula")
        unlockedBiomes = biomes

        var selected = (defaults.stringArray(forKey: Keys.selectedRelics) ?? [RelicID.stableCore.rawValue])
            .compactMap(RelicID.init(rawValue:))
        if selected.isEmpty { selected = [.stableCore] }
        selectedRelics = selected

        selectedBiomeID = defaults.string(forKey: Keys.biome) ?? "nebula"
        tutorialCompleted = defaults.bool(forKey: Keys.tutorial)
    }

    func recordRun(score: Int, earnedFragments: Int) {
        fragments += earnedFragments
        if score > bestScore { bestScore = score }
        persist()
    }

    func unlockRelic(_ relic: RelicID) -> Bool {
        guard !unlockedRelics.contains(relic) else { return true }
        guard fragments >= relic.fragmentCost else { return false }
        fragments -= relic.fragmentCost
        unlockedRelics.insert(relic)
        persist()
        return true
    }

    func unlockBiome(_ biome: Biome) -> Bool {
        guard !unlockedBiomes.contains(biome.id) else { return true }
        guard fragments >= biome.fragmentCost else { return false }
        fragments -= biome.fragmentCost
        unlockedBiomes.insert(biome.id)
        persist()
        return true
    }

    func toggleRelicSelection(_ relic: RelicID) {
        guard unlockedRelics.contains(relic) else { return }
        if selectedRelics.contains(relic) {
            if selectedRelics.count > 1 {
                selectedRelics.removeAll { $0 == relic }
            }
        } else if selectedRelics.count < 3 {
            selectedRelics.append(relic)
        }
        persist()
    }

    func selectBiome(_ id: String) {
        guard unlockedBiomes.contains(id) else { return }
        selectedBiomeID = id
        persist()
    }

    func completeTutorial() {
        tutorialCompleted = true
        persist()
    }

    private func persist() {
        defaults.set(fragments, forKey: Keys.fragments)
        defaults.set(bestScore, forKey: Keys.bestScore)
        defaults.set(unlockedRelics.map(\.rawValue), forKey: Keys.relics)
        defaults.set(Array(unlockedBiomes), forKey: Keys.biomes)
        defaults.set(selectedRelics.map(\.rawValue), forKey: Keys.selectedRelics)
        defaults.set(selectedBiomeID, forKey: Keys.biome)
        defaults.set(tutorialCompleted, forKey: Keys.tutorial)
    }
}
