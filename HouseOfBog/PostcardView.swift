import SwiftUI

/// The postcard layout used both on-screen and when rendered for sharing.
/// Adapts to dark mode via Color(.systemBackground) and Color(.label).
struct PostcardView: View {
    let bog: BogImage
    /// True only when rendering a copy that's actually being sent to someone
    /// else — bakes a small App Store call-to-action into the image itself,
    /// so it travels with the postcard even if any accompanying caption text
    /// gets stripped along the way. Never shown for on-screen browsing, and
    /// never shown on a copy the person is keeping for themselves.
    var includePromo: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 4) {
            Text("The House of Bog")
                .font(.headline)
                .foregroundStyle(Color(.label))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
                .accessibilityHidden(true)  // decorative header

            Image(bog.assetName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 4)
                .accessibilityLabel(bog.title)
                .accessibilityAddTraits(.isImage)

            Text(bog.title)
                .font(.subheadline)
                .foregroundStyle(Color(.secondaryLabel))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.bottom, includePromo ? 2 : 8)
                .accessibilityLabel("Location: \(bog.title)")

            if includePromo {
                Text("Get The House of Bog — on the App Store")
                    .font(.caption2)
                    .italic()
                    .foregroundStyle(Color(.tertiaryLabel))
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)
                    .accessibilityHidden(true)
            }
        }
        .background(Color(.systemBackground))
    }
}

#Preview {
    PostcardView(bog: allBogs[0])
        .frame(height: 400)
}
