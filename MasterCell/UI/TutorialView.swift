import SwiftUI

struct TutorialView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var page = 0

    private let pages: [(title: String, body: String, icon: String)] = [
        ("Bienvenue", "Master Cell est un puzzle hexagonal tactique. Fusionnez les cellules d'énergie pour marquer des points.", "hexagon.fill"),
        ("Déplacer & fusionner", "Touchez une cellule, puis une case voisine vide ou une cellule fusionnable du même niveau.", "hand.tap.fill"),
        ("Vagues & parasites", "Atteignez le score cible ou éliminez les parasites. Survivez 10 vagues pour gagner.", "waveform.path.ecg"),
    ]

    var body: some View {
        ZStack {
            Color(hex: "0D0D12").ignoresSafeArea()
            VStack(spacing: 32) {
                Image(systemName: pages[page].icon)
                    .font(.system(size: 64))
                    .foregroundStyle(Color(hex: "00E5FF"))
                Text(pages[page].title)
                    .font(.title.bold())
                Text(pages[page].body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 24)

                Spacer()

                Button(page < pages.count - 1 ? "Suivant" : "Commencer") {
                    if page < pages.count - 1 {
                        page += 1
                    } else {
                        progress.completeTutorial()
                    }
                }
                .buttonStyle(MCPrimaryButtonStyle(accent: Color(hex: "00E5FF")))
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
            .padding(.top, 60)
        }
    }
}
