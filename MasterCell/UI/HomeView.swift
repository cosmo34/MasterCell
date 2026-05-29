import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var gameCenter: GameCenterService
    @State private var navigateToGame = false
    @State private var dailyMode = false
    @State private var showShop = false

    private var biome: Biome { Biome.byID(progress.selectedBiomeID) }

    var body: some View {
        ZStack {
            MasterCellTheme.background(for: biome).ignoresSafeArea()
            VStack(spacing: 28) {
                header
                statsCard
                actionButtons
                Spacer()
            }
            .padding(24)
        }
        .navigationDestination(isPresented: $navigateToGame) {
            GameView(
                mode: dailyMode ? .daily : .classic,
                relics: progress.selectedRelics,
                biomeID: progress.selectedBiomeID
            )
        }
        .sheet(isPresented: $showShop) {
            ShopView()
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("Master Cell")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(MasterCellTheme.accent(for: biome))
            Text("Fusionnez. Propagez. Dominez.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 40)
    }

    private var statsCard: some View {
        HStack(spacing: 24) {
            statBlock(title: "Fragments", value: "\(progress.fragments)")
            statBlock(title: "Record", value: "\(progress.bestScore)")
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func statBlock(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title2.bold().monospacedDigit())
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 14) {
            Button {
                dailyMode = false
                navigateToGame = true
            } label: {
                label("Jouer", systemImage: "play.fill")
            }
            .buttonStyle(MCPrimaryButtonStyle(accent: MasterCellTheme.accent(for: biome)))

            Button {
                dailyMode = true
                navigateToGame = true
            } label: {
                label("Défi du jour", systemImage: "calendar")
            }
            .buttonStyle(MCSecondaryButtonStyle())

            HStack(spacing: 14) {
                Button { showShop = true } label: {
                    label("Boutique", systemImage: "bag.fill")
                }
                .buttonStyle(MCSecondaryButtonStyle())

                if gameCenter.isAuthenticated {
                    Text(gameCenter.localPlayerName ?? "Game Center")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func label(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
    }
}

struct MCPrimaryButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.black)
            .background(accent.opacity(configuration.isPressed ? 0.7 : 1), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct MCSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
