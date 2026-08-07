import SwiftUI
import Intents
import AppIntents

/// Shown when a specific bog is opened from outside the app's own buttons —
/// a Spotlight search result, a Shortcut, Siri, or a widget tap.
struct BogDetailView: View {
    let bog: BogImage
    @State private var gameState = GameState.shared

    private var isAvailable: Bool {
        gameState.availableBogs.contains(where: { $0.id == bog.id })
    }

    var body: some View {
        GeometryReader { geo in
            if gameState.isGameOver {
                GameOverFallback()
            } else if !isAvailable {
                BogNoLongerAvailableView()
            } else {
                VStack(spacing: 0) {
                    PostcardView(bog: bog)
                        .frame(maxHeight: .infinity)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Postcard: \(bog.title)")

                    BogActionBar(bog: bog, width: geo.size.width)
                }
            }
        }
        .navigationTitle(bog.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard isAvailable else { return }
            // Lets Siri/Spotlight/widgets learn this pattern even when the
            // person reached this bog by hand rather than by asking for it —
            // system-driven opens are already known automatically, but
            // manual, in-app usage isn't unless we donate it ourselves.
            let intent = ShowBogIntent()
            intent.bog = bog.asEntity
            _ = try? await IntentDonationManager.shared.donate(intent: intent)
        }
    }
}

#Preview {
    NavigationStack { BogDetailView(bog: allBogs[0]) }
}
