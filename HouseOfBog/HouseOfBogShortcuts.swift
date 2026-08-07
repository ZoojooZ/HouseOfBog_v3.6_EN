import AppIntents

/// Registers ready-made Shortcuts + Siri phrases. Just by existing in the app
/// target, the system finds this automatically — no manual registration call
/// needed (Apple discovers AppShortcutsProvider conformances at launch).
struct HouseOfBogShortcuts: AppShortcutsProvider {

    static var shortcutTileColor: ShortcutTileColor = .navy

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ShowRandomBogIntent(),
            phrases: [
                "Show me a bog of the day in \(.applicationName)",
                "Open bog of the day in \(.applicationName)",
                "I'm feeling lucky in \(.applicationName)"
            ],
            shortTitle: "Bog of the Day",
            systemImageName: "sparkles"
        )

        AppShortcut(
            intent: ShowBogIntent(),
            phrases: [
                "Show \(\.$bog) in \(.applicationName)",
                "Open \(\.$bog) postcard in \(.applicationName)"
            ],
            shortTitle: "Show a Bog",
            systemImageName: "photo"
        )
    }
}
