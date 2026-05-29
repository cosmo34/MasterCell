import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Reliques") {
                    ForEach(RelicID.allCases) { relic in
                        relicRow(relic)
                    }
                }
                Section("Biomes") {
                    ForEach(Biome.all) { biome in
                        biomeRow(biome)
                    }
                }
                Section("Équipement (max 3)") {
                    ForEach(RelicID.allCases.filter { progress.unlockedRelics.contains($0) }) { relic in
                        Toggle(isOn: binding(for: relic)) {
                            Text(relic.displayName)
                        }
                    }
                }
            }
            .navigationTitle("Boutique")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }

    private func relicRow(_ relic: RelicID) -> some View {
        let unlocked = progress.unlockedRelics.contains(relic)
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(relic.displayName).font(.headline)
                Text(relic.description).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if unlocked {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
            } else {
                Button("\(relic.fragmentCost) ◆") {
                    _ = progress.unlockRelic(relic)
                }
                .disabled(progress.fragments < relic.fragmentCost)
            }
        }
    }

    private func biomeRow(_ biome: Biome) -> some View {
        let unlocked = progress.unlockedBiomes.contains(biome.id)
        return HStack {
            Text(biome.name)
            Spacer()
            if unlocked {
                Button(progress.selectedBiomeID == biome.id ? "Actif" : "Choisir") {
                    progress.selectBiome(biome.id)
                }
                .disabled(progress.selectedBiomeID == biome.id)
            } else {
                Button("\(biome.fragmentCost) ◆") {
                    _ = progress.unlockBiome(biome)
                }
                .disabled(progress.fragments < biome.fragmentCost)
            }
        }
    }

    private func binding(for relic: RelicID) -> Binding<Bool> {
        Binding(
            get: { progress.selectedRelics.contains(relic) },
            set: { _ in progress.toggleRelicSelection(relic) }
        )
    }
}
