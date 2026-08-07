import AppIntents

/// "Show [a specific bog] in House of Bog" — used by:
///  - Tapping a BogEntity search result in Spotlight
///  - A Shortcut built with a specific bog chosen
///  - Siri, once phrased naturally: "Show [title] in House of Bog"
///  - The widget's tap target for whichever bog it's currently displaying
struct ShowBogIntent: AppIntent {
    static var title: LocalizedStringResource = "Show Bog"
    static var description = IntentDescription("Opens a specific House of Bog postcard.")

    // Bring the app to the foreground so the person actually sees the postcard,
    // rather than this just running silently in the background.
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Bog")
    var bog: BogEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Show \(\.$bog)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        AppNavigator.shared.open(bogID: bog.id)
        return .result()
    }
}

/// "Bog of the Day" — the App Intents equivalent of the in-app "I'm Feeling
/// Lucky" button. No parameters, so it's the one that shows up as a plain
/// one-tap Siri Suggestion / Spotlight action / widget button.
struct ShowRandomBogIntent: AppIntent {
    static var title: LocalizedStringResource = "Bog of the Day"
    static var description = IntentDescription(
        "Shows a random House of Bog postcard — the same pick as the app's 'I'm Feeling Lucky' button."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<BogEntity> {
        let bog = GameState.shared.availableBogs.randomElement() ?? allBogs[0]
        AppNavigator.shared.open(bogID: bog.id)
        return .result(value: bog.asEntity)
    }
}
