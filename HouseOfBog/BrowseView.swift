import SwiftUI
import Intents
import AppIntents

struct BrowseView: View {
    @State private var gameState = GameState.shared
    @State private var currentIndex: Int = GameState.shared.availableBogs.randomElement()?.id ?? 0

    private var bogs: [BogImage] { gameState.availableBogs }

    var body: some View {
        GeometryReader { geo in
            if gameState.isGameOver {
                GameOverFallback()
            } else {
                VStack(spacing: 0) {

                    // ── Swipe hint ──
                    Text("SWIPE TO VIEW BOGS")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                        .accessibilityHidden(true)

                    // ── TabView paging — native swipe + bounce + page dots ──
                    TabView(selection: $currentIndex) {
                        ForEach(bogs) { bog in
                            PostcardView(bog: bog)
                                .tag(bog.id)
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("Postcard: \(bog.title)")
                                .accessibilityHint("Swipe left or right to see other bogs")
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .frame(maxHeight: .infinity)
                    .onChange(of: currentIndex) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if let bog = bogs.first(where: { $0.id == currentIndex }) {
                            Task {
                                let intent = ShowBogIntent()
                                intent.bog = bog.asEntity
                                _ = try? await IntentDonationManager.shared.donate(intent: intent)
                            }
                        }
                    }
                    .onChange(of: gameState.currentLevel) {
                        // The level just advanced out from under us — land on
                        // whatever's first in the new level rather than an
                        // id that no longer exists in this TabView.
                        currentIndex = bogs.first?.id ?? 0
                    }

                    // ── Page counter ──
                    Text("\(currentBogPosition + 1) of \(bogs.count)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .padding(.bottom, 2)
                        .accessibilityLabel("Bog \(currentBogPosition + 1) of \(bogs.count)")

                    // ── Keep / Send ──
                    if let bog = bogs.first(where: { $0.id == currentIndex }) {
                        BogActionBar(bog: bog, width: geo.size.width)
                    }
                }
            }
        }
        .navigationTitle("House of Bog")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The position of the current bog within this level's bogs.
    private var currentBogPosition: Int {
        bogs.firstIndex(where: { $0.id == currentIndex }) ?? 0
    }
}

#Preview {
    NavigationStack { BrowseView() }
}
