import SwiftUI

struct ResultsView: View {
    let score: Int
    let wave: Int
    let victory: Bool
    let fragments: Int
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color(hex: "0D0D12").ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: victory ? "crown.fill" : "arrow.counterclockwise")
                    .font(.system(size: 56))
                    .foregroundStyle(victory ? Color(hex: "FFD60A") : Color(hex: "FF4D6D"))

                Text(victory ? "Victoire !" : "Partie terminée")
                    .font(.largeTitle.bold())

                VStack(spacing: 8) {
                    Text("Score : \(score)")
                    Text("Vague atteinte : \(wave)")
                    Text("+\(fragments) fragments")
                        .foregroundStyle(Color(hex: "00E5FF"))
                }
                .font(.title3.monospacedDigit())

                Button(action: onDismiss) {
                    Text("Continuer")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(MCPrimaryButtonStyle(accent: Color(hex: "00E5FF")))
                .padding(.horizontal, 32)
                .padding(.top, 16)
            }
            .padding(32)
        }
    }
}
