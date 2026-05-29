import SwiftUI

struct GameView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var gameCenter: GameCenterService
    @Environment(\.dismiss) private var dismiss

    @StateObject private var session: GameSession
    @State private var showResults = false

    private var biome: Biome { Biome.byID(progress.selectedBiomeID) }

    init(mode: RunMode, relics: [RelicID], biomeID: String) {
        _session = StateObject(wrappedValue: GameSession(mode: mode, relics: relics, biomeID: biomeID))
    }

    var body: some View {
        let engine = session.engine
        let waveConfig = engine.currentWaveConfig()

        ZStack {
            MasterCellTheme.background(for: biome).ignoresSafeArea()

            VStack(spacing: 12) {
                hud(waveConfig: waveConfig, engine: engine)
                HexGridView(
                    cells: engine.cells,
                    selected: session.selectedCoord,
                    validTargets: session.validTargetsForSelection(),
                    accent: MasterCellTheme.accent(for: biome),
                    onTap: handleTap
                )
                .padding(.horizontal, 8)

                controls(engine: engine)
            }
            .padding(.vertical, 12)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Quitter") { endRun() }
            }
        }
        .onChange(of: session.engine.phase) { _, phase in
            handlePhaseChange(phase)
        }
        .onChange(of: session.lastMove) { _, move in
            guard let move else { return }
            if move.scoreGained > 0 {
                HapticsService.merge()
                SoundService.playMerge(level: min(move.chainReactions + 1, 5))
            }
        }
        .fullScreenCover(isPresented: $showResults) {
            ResultsView(
                score: session.engine.score,
                wave: session.engine.wave,
                victory: isVictory,
                fragments: session.fragmentsEarned,
                onDismiss: {
                    showResults = false
                    dismiss()
                }
            )
        }
    }

    private var isVictory: Bool {
        if case .victory = session.engine.phase { return true }
        return false
    }

    private func hud(waveConfig: WaveConfig, engine: GameEngine) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text("Vague \(waveConfig.waveNumber)")
                Spacer()
                Text(session.runMode == .daily ? "Daily" : "Classique")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .font(.headline)

            HStack {
                metric("Score", "\(engine.score)")
                metric("Vague", "\(engine.waveScore)/\(waveConfig.scoreTarget)")
                metric("Stab.", "\(engine.stability)")
            }
            ProgressView(value: Double(engine.waveScore), total: Double(waveConfig.scoreTarget))
                .tint(MasterCellTheme.accent(for: biome))
        }
        .padding(.horizontal, 20)
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Text(value).font(.subheadline.bold().monospacedDigit())
        }
        .frame(maxWidth: .infinity)
    }

    private func controls(engine: GameEngine) -> some View {
        HStack(spacing: 16) {
            Button {
                session.useSpecial()
                SoundService.playTap()
            } label: {
                Label("Surge", systemImage: "bolt.fill")
            }
            .disabled(engine.specialCooldown > 0 || engine.phase != .playing)
            .buttonStyle(MCSecondaryButtonStyle())

            if case .waveComplete = engine.phase {
                Button {
                    session.advanceWave()
                    HapticsService.waveComplete()
                    SoundService.playWaveComplete()
                } label: {
                    Text("Vague suivante")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(MCPrimaryButtonStyle(accent: MasterCellTheme.accent(for: biome)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func handleTap(_ coord: HexCoord) {
        HapticsService.select()
        SoundService.playTap()
        session.select(coord)
    }

    private func handlePhaseChange(_ phase: GamePhase) {
        switch phase {
        case .waveComplete:
            HapticsService.waveComplete()
        case .victory, .defeated:
            HapticsService.defeat()
            SoundService.playDefeat()
            if case .victory = phase { SoundService.playWaveComplete() }
            endRun()
        case .playing:
            break
        }
    }

    private func endRun() {
        progress.recordRun(score: session.engine.score, earnedFragments: session.fragmentsEarned)
        gameCenter.submitScore(session.engine.score)
        showResults = true
    }
}
