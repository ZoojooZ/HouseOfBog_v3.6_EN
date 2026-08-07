import SwiftUI
import Intents
import AppIntents

struct LuckView: View {
    @State private var gameState = GameState.shared
    @State private var currentBog: BogImage

    init() {
        _currentBog = State(initialValue: GameState.shared.availableBogs.randomElement()!)
    }

    var body: some View {
        GeometryReader { geo in
            if gameState.isGameOver {
                GameOverFallback()
            } else {
                VStack(spacing: 0) {

                    // ── Postcard ──
                    PostcardView(bog: currentBog)
                        .frame(maxHeight: .infinity)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Postcard: \(currentBog.title)")
                        .accessibilityValue(currentBog.title)

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentBog = gameState.availableBogs.randomElement() ?? currentBog
                        }
                    } label: {
                        BogButton(label: "NEXT")
                    }
                    .accessibilityLabel("Show a different random bog")
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                    // ── Keep / Send ──
                    BogActionBar(bog: currentBog, width: geo.size.width)
                }
            }
        }
        .navigationTitle("Bog of the Day")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: gameState.currentLevel) {
            currentBog = gameState.availableBogs.randomElement() ?? currentBog
        }
        .task {
            // Teaches Siri/Spotlight this habit even though it was triggered
            // by hand rather than by asking for it — see BogDetailView for
            // the equivalent donation on the ShowBogIntent path.
            _ = try? await IntentDonationManager.shared.donate(intent: ShowRandomBogIntent())
        }
    }
}

#Preview {
    NavigationStack { LuckView() }
}
