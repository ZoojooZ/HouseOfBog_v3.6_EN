import SwiftUI
import UIKit
import Photos

// MARK: - Shared postcard + share logic (used by both BrowseView and LuckView)

@Observable
final class PostcardViewModel {

    // MARK: Image cache
    private static let cache = NSCache<NSString, UIImage>()

    /// Load an image by asset name, returning a cached copy if available.
    func cachedImage(named name: String) -> UIImage? {
        if let hit = Self.cache.object(forKey: name as NSString) { return hit }
        guard let img = UIImage(named: name) else { return nil }
        Self.cache.setObject(img, forKey: name as NSString)
        return img
    }

    // MARK: Share sheet state
    var shareItems: [Any]? = nil
    var isSharing = false
    /// Set by the share sheet's completion handler once it's dismissed —
    /// true only if the person actually finished sending, not on cancel.
    var lastShareCompleted = false

    // MARK: Save-to-Photos state
    var isSaving = false
    var saveResult: SaveResult? = nil

    enum SaveResult: Equatable {
        case success
        case deniedPermission
        case failed
    }

    /// Render the postcard for `bog`.
    @MainActor
    private func renderPostcard(bog: BogImage, width: CGFloat, includePromo: Bool) -> UIImage? {
        let content = PostcardView(bog: bog, includePromo: includePromo).frame(width: width)
        let renderer = ImageRenderer(content: content)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }

    /// Render the postcard for `bog`, then present the share sheet.
    /// Always includes the App Store promo footer, since this copy is going to someone else.
    @MainActor
    func prepareAndShare(bog: BogImage, width: CGFloat) async {
        guard let image = renderPostcard(bog: bog, width: width, includePromo: true) else { return }
        shareItems = [image, "Get The House of Bog on the App Store: https://apps.apple.com/app/the-house-of-bog"]
        isSharing = true
    }

    /// Renders and permanently saves the postcard to the person's own Photos
    /// library — a real save, not something that expires. No promo footer,
    /// since this copy is for the person themselves, not being sent onward.
    @MainActor
    func saveToPhotos(bog: BogImage, width: CGFloat) async {
        isSaving = true
        defer { isSaving = false }

        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            saveResult = .deniedPermission
            return
        }

        guard let image = renderPostcard(bog: bog, width: width, includePromo: false) else {
            saveResult = .failed
            return
        }

        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
            saveResult = .success
        } catch {
            saveResult = .failed
        }
    }

    // MARK: Haptics
    func impactLight()  { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    func impactMedium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
}
