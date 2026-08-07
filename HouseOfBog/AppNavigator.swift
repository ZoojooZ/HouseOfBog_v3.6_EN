import SwiftUI
import Observation

/// The routes MainView's NavigationStack can be driven to programmatically —
/// either by a person tapping a button, or by the system running an App Intent
/// (Siri, Shortcuts, Spotlight, or a widget button).
enum BogRoute: Hashable {
    case browse
    case luck
    case detail(Int)
}

/// A single shared navigation coordinator. App Intents run on arbitrary
/// contexts (no guaranteed access to whatever View is currently on screen),
/// so this gives them — and the app's own buttons — one common way to steer
/// the NavigationStack.
@Observable
final class AppNavigator {
    static let shared = AppNavigator()
    private init() {}

    var path: [BogRoute] = []

    /// Used by ShowBogIntent (Siri / Shortcuts / Spotlight / widget tap on a specific bog).
    func open(bogID: Int) {
        path = [.detail(bogID)]
    }

    func openBrowse() { path = [.browse] }
    func openLuck() { path = [.luck] }
}
