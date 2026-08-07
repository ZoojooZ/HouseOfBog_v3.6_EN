import SwiftUI

struct MainView: View {
    @State private var navigator = AppNavigator.shared
    @State private var gameState = GameState.shared

    var body: some View {
        NavigationStack(path: $navigator.path) {
            ZStack {
                // Background image — fills screen proportionally
                Image("MainBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                if gameState.isGameOver {
                    VStack {
                        Spacer()
                        Text("THERE IS NO ESCAPE")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .accessibilityLabel("There is no escape")
                        Text("Management is not responsible.")
                            .font(.system(size: 16))
                            .foregroundStyle(.gray)
                            .padding(.bottom, 60)
                        Spacer()
                    }
                } else {
                    VStack(spacing: 20) {
                        Spacer()

                        NavigationLink(value: BogRoute.browse) {
                            BogButton(label: "BOGS")
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Browse bogs")
                        .accessibilityHint("Swipe through the House of Bog postcards")

                        NavigationLink(value: BogRoute.luck) {
                            BogButton(label: "BOG OF THE DAY  —  I'm Feeling Lucky")
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Bog of the day")
                        .accessibilityHint("Shows a random House of Bog postcard")

                        Spacer()
                            .frame(height: 60)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: BogRoute.self) { route in
                switch route {
                case .browse:
                    BrowseView()
                case .luck:
                    LuckView()
                case .detail(let id):
                    if let bog = allBogs.first(where: { $0.id == id }) {
                        BogDetailView(bog: bog)
                    }
                }
            }
        }
    }
}

// MARK: - Reusable styled button
struct BogButton: View {
    let label: String

    var body: some View {
        Text(label)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.vertical, 14)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .background(Color(white: 0.15, opacity: 0.85))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
    }
}

#Preview { MainView() }
