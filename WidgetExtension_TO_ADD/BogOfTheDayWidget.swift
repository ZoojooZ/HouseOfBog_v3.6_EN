import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Timeline

struct BogOfTheDayEntry: TimelineEntry {
    let date: Date
    let bog: BogImage
}

struct BogOfTheDayProvider: TimelineProvider {

    func placeholder(in context: Context) -> BogOfTheDayEntry {
        BogOfTheDayEntry(date: Date(), bog: allBogs[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (BogOfTheDayEntry) -> Void) {
        completion(BogOfTheDayEntry(date: Date(), bog: bogForToday()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BogOfTheDayEntry>) -> Void) {
        let now = Date()
        let bog = bogForToday()
        let entry = BogOfTheDayEntry(date: now, bog: bog)

        let nextMidnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(86_400)

        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))

        // Tell the system this widget's "Bog of the Day" action is relevant
        // right now, so it can be suggested in the Smart Stack / Siri.
        // (Only meaningful on real devices/OS versions that support it —
        // safe to attempt unconditionally, it just no-ops otherwise.)
        Task {
            let relevantIntent = RelevantIntent(
                ShowRandomBogIntent(),
                widgetKind: "BogOfTheDayWidget",
                relevance: RelevantContext.date(from: now, to: nextMidnight)
            )
            try? await RelevantIntentManager.shared.updateRelevantIntents([relevantIntent])
        }
    }

    /// Same bog all day, changes at midnight — deterministic so the widget
    /// doesn't jump around every time the system happens to refresh it.
    /// Picks from the *current level* (GameState, read via the shared App
    /// Group) so the widget never shows a bog from a level that's already
    /// been passed — if the App Group isn't set up yet, GameState falls
    /// back to treating everyone as Level 1.
    private func bogForToday() -> BogImage {
        let pool = GameState.shared.availableBogs
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return pool[dayOfYear % pool.count]
    }
}

// MARK: - View

struct BogOfTheDayWidgetView: View {
    var entry: BogOfTheDayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        var openThisBog: ShowBogIntent {
            let intent = ShowBogIntent()
            intent.bog = entry.bog.asEntity
            return intent
        }

        return Button(intent: openThisBog) {
            ZStack(alignment: .bottom) {
                Image(entry.bog.assetName)
                    .resizable()
                    .scaledToFill()

                LinearGradient(
                    colors: [.black.opacity(0.65), .clear],
                    startPoint: .bottom,
                    endPoint: .center
                )

                HStack(alignment: .bottom) {
                    Text(entry.bog.title)
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    if family != .systemSmall {
                        Button(intent: ShowRandomBogIntent()) {
                            Image(systemName: "shuffle")
                                .font(.caption)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.black.opacity(0.55))
                    }
                }
                .padding(8)
            }
        }
        .buttonStyle(.plain)
        .containerBackground(for: .widget) { Color.black }
    }
}

// MARK: - Widget

struct BogOfTheDayWidget: Widget {
    let kind = "BogOfTheDayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BogOfTheDayProvider()) { entry in
            BogOfTheDayWidgetView(entry: entry)
        }
        .configurationDisplayName("Bog of the Day")
        .description("A fresh House of Bog postcard, every day. Tap to open it, or shuffle for another.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct HouseOfBogWidgetBundle: WidgetBundle {
    var body: some Widget {
        BogOfTheDayWidget()
    }
}
