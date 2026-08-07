import SwiftUI

/// Shown if Browse/Luck/Detail is somehow reached after the house has
/// already ended — normally can't happen from MainView (it swaps to
/// EndingView instead), but a stale Siri/Shortcuts/Spotlight/widget request
/// from before the ending could still try. The app stays completely normal
/// and functional here — this is just a screen, never a dead end.
struct GameOverFallback: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("There's nowhere left to go.")
                .font(.headline)
            Text("The House of Bog is finished with you.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Shown when a specific bog from an earlier, already-passed level is
/// requested (e.g. an old Shortcut). There's no going back.
struct BogNoLongerAvailableView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("That one's gone.")
                .font(.headline)
            Text("There's no going back to an earlier room in the House of Bog.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
