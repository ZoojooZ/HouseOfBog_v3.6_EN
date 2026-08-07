import SwiftUI
import UIKit

/// Wraps UIActivityViewController for use in SwiftUI.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    /// Called once the share sheet is dismissed. `completed` is true only if
    /// the person actually finished sending/saving via one of the share
    /// options — false for cancel/dismiss. Callers that need to know
    /// "did this really get sent" (rather than just "was the sheet shown")
    /// should key off this rather than presentation state alone.
    var onComplete: ((Bool) -> Void)? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        vc.excludedActivityTypes = [
            .assignToContact,
            .addToReadingList,
            .openInIBooks,
            .markupAsPDF,
        ]
        vc.completionWithItemsHandler = { _, completed, _, _ in
            onComplete?(completed)
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
