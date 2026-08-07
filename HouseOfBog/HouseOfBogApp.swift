import SwiftUI

@main
struct HouseOfBogApp: App {
    init() {
        HouseOfBogShortcuts.updateAppShortcutParameters()
    }

    var body: some Scene {
        WindowGroup {
            MainView()
        }
    }
}
