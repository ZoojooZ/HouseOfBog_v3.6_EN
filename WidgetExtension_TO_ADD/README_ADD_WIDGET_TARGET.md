# Adding the "Bog of the Day" widget

This folder is deliberately **outside** `HouseOfBog.xcodeproj` — adding a whole
new extension target by hand-editing the project file is too easy to get
subtly wrong in a way that only shows up as a baffling Xcode error. Xcode's
own "New Target" wizard does it correctly in about 30 seconds, so use that
instead:

## 1. Create the target

1. Open `HouseOfBog.xcodeproj` in Xcode.
2. **File → New → Target…**
3. Choose **Widget Extension**, click Next.
4. Product Name: `HouseOfBogWidget`
5. Uncheck "Include Configuration Intent" (we're using a plain `TimelineProvider`, not a configurable one).
6. Finish. When Xcode asks whether to activate the new scheme, choose **Activate**.

Xcode will generate a starter `HouseOfBogWidget.swift` (or similar) inside a
new `HouseOfBogWidget/` folder — **delete that generated file**, then drag
`BogOfTheDayWidget.swift` from this folder into the new target's group in
Xcode (make sure "Copy items if needed" is checked, and the target membership
checkbox for `HouseOfBogWidget` is ticked).

## 2. Share the data/entity/intent files with the widget

The widget needs `BogData.swift`, `BogEntity.swift`, `BogIntents.swift`, and
`GameState.swift` from the main app — these already exist in the `HouseOfBog`
group. Select all four in Xcode's file navigator, open the **File Inspector**
(right-hand panel), and under **Target Membership**, tick the new
`HouseOfBogWidget` checkbox alongside the existing `HouseOfBog` one. Each
file now compiles into both targets.

(`AppNavigator.swift`, `BogDetailView.swift`, `BogActionBar.swift`,
`BogDecisions.swift`, `GameOverFallback.swift`, and
`HouseOfBogShortcuts.swift` do **not** need to be shared — the widget only
opens bogs via `ShowBogIntent`/`ShowRandomBogIntent`, which already handle
that.)

## 3. Add the App Group (so the widget knows which level you're on)

The widget and the main app run as separate processes with separate storage
by default — without this step, the widget can't see `GameState`'s current
level and will just always show Level 1 content (harmless, but not accurate
once you've moved past Level 1).

For **both** the `HouseOfBog` target and the new `HouseOfBogWidget` target:

1. Select the target → **Signing & Capabilities** → **+ Capability** → **App Groups**
2. Click **+** under App Groups, enter: `group.com.zoojooz.hob`
3. Make sure it's checked/enabled on both targets

That's it — `GameState.swift` already looks for this exact group ID and
falls back gracefully to Level 1 if it's ever missing, so nothing breaks if
this step is skipped, it just won't be level-aware.

## 4. Build

Select the `HouseOfBogWidget` scheme and Run — it'll launch the widget
gallery in the simulator/device so you can add it to a Home Screen or Lock
Screen to see it live. Long-press any Home Screen, tap the `+`, search
"House of Bog", and you'll see the small and medium sizes.

## What it does

- Shows the day's bog (same one all day, changes at midnight).
- Tapping the postcard opens the app straight to that bog.
- The shuffle button (medium size only) picks a new random bog without
  leaving the widget — it's an interactive widget button wired to the same
  `ShowRandomBogIntent` used by Siri/Shortcuts, opening the app to show it.
