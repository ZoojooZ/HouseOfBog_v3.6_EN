# The House of Bog — iOS (v3.1)

## v3.1 — Critical fix: the project would not build

Every image in this project was in **WebP format, which Xcode's asset
catalog compiler has never supported** — only PNG, JPEG, HEIF, and PDF are
valid for `.imageset` (confirmed against Apple's own Asset Catalog Format
Reference). This mistake was introduced early (v2.1) and went uncaught
through every version since, because none of this could be test-built in a
real Xcode environment along the way — the first real build, on your
machine, surfaced it immediately. Sorry for the wasted round-trip.

Fixed in this version:
- **All 50 bog images converted from WebP to PNG**, with every
  `Contents.json` updated to match. This is the fix for "references a file
  that does not have a valid extension" on every `i_XX` imageset.
- **`AppIcon.appiconset/Contents.json` had a real mismatch**: the iPhone
  40×40@2x slot (which needs an 80×80 pixel file) was pointing at
  `icon_40.png` (only 40×40) instead of `icon_80.png` (which existed and
  was correct, just unused for that slot). This was very likely the cause
  of the "unassigned child" confusion in Xcode's icon editor too — fixed by
  pointing that slot at the right file.
- **`LaunchScreen.storyboard` referenced `image="AppIcon"`** — but `AppIcon`
  is an `.appiconset`, not a regular `.imageset`, and isn't reliably
  loadable as a plain image the way a storyboard `imageView` expects. This
  is almost certainly why the storyboard editor couldn't open at all.
  Simplified the launch screen to background + title text only, which is
  what was actually documented as the intent anyway.

One tradeoff worth knowing about: PNG doesn't compress as well as WebP would
have, so the image bundle is now ~30 MB instead of the ~4 MB WebP claimed
(falsely) to achieve. This is completely normal for an app with 50 images
and not a problem — App Store apps regularly ship much larger — but if
bundle size ever becomes a real concern, JPEG (also fully supported, and
much better suited to photographic content than PNG) would be the next
place to look, not WebP.

---

## What's new in v3.0 — Levels, an ending, and Keep/Send everywhere

The core mechanic, merged from a parallel build with a genuinely better idea
than the standalone "Gift" screen v2.3 shipped with (which this replaces —
`GiftPack.swift`/`GiftView.swift` are gone):

- **50 bogs across 3 levels** (`BogData.swift` — 24 / 14 / 12). Only the
  current level is ever shown, browsable, searchable, or offered by Siri.
- **`GameState.swift`** — the trap. Level 1 → 2 after any **3 sends** (doesn't
  matter which bogs). Level 2 → 3 once *every* Level 2 bog has been sent.
  Level 3 → the end once every Level 3 bog has been sent. **There is no way
  back** — nothing in this codebase moves `currentLevel` backward, ever.
- **The ending** — once Level 3 is exhausted, `MainView` permanently shows
  *"THERE IS NO ESCAPE. Management is not responsible."* This is just a
  screen, not a crash or a dead app — reopening the app always shows this
  cleanly, same as any game with a single, final ending. Worth mentioning
  in the App Store description so it doesn't read as a bug to reviewers.
- **Keep, everywhere, unlimited** — every bog now has both **Keep** (a real,
  permanent save to Photos) and **Send** buttons (`BogActionBar.swift`).
  Per bog, it's one or the other, never both, and once decided it's locked
  (`BogDecisions.swift`) — that's the tension. But there's no cap on how
  many *different* bogs you can keep — only **sending** counts toward level
  progression, so saving one to show someone standing right next to you
  never costs anything.
- **App Intents now respect the level** — `ShowRandomBogIntent` only picks
  from the current level; Spotlight/Shortcuts suggestions
  (`BogEntityQuery.suggestedEntities`) only surface current-level bogs.
  Opening an old link to an already-passed bog shows a graceful "that one's
  gone" screen (`GameOverFallback.swift`) rather than breaking.
- **Widget is level-aware** — reads `GameState` via a shared **App Group**
  (`group.com.zoojooz.hob`) so it shows a bog from whatever level you're
  actually on, not always Level 1. Falls back to Level 1 gracefully if the
  App Group capability hasn't been added yet in Xcode (one extra step now
  in `WidgetExtension_TO_ADD/README_ADD_WIDGET_TARGET.md`).
- **Titles for bogs 21–49 are draft English translations** of the original
  French — worth a read-through and adjustment pass, since the exact wording
  is part of the joke (a few, like "Cuatome Checkpoint," were deliberately
  left slightly "off" to match what read as intentionally glitchy/uneasy
  phrasing in the source — worth confirming that reading was right).

---

## What's new in v2.2 — Apple system integration

Full **App Intents** integration, giving House of Bog a presence across
Siri, Spotlight, Shortcuts, and a Home Screen widget — without any of it
needing to be programmed by hand from scratch.

- **`BogEntity.swift`** — the "value representation" of a postcard (`AppEntity`).
  Also conforms to `IndexedEntity`, which is what makes every bog automatically
  searchable in **Spotlight** by title, no separate indexing code required.
- **`BogIntents.swift`** — two App Intents:
  - `ShowBogIntent` — opens one specific bog (parameterized, so Siri/Shortcuts/
    Spotlight can all target an exact postcard by name).
  - `ShowRandomBogIntent` — "Bog of the Day," the App Intents equivalent of the
    in-app "I'm Feeling Lucky" button.
- **`HouseOfBogShortcuts.swift`** — registers both intents as ready-made **App
  Shortcuts** with natural-language Siri phrases (e.g. "Show me a bog of the
  day in House of Bog"). No user setup required — these appear automatically
  once the app's installed.
- **`AppNavigator.swift`** — a small shared coordinator so intents (which can
  run without any view on screen) can still steer the app's navigation to the
  right place.
- **`BogDetailView.swift`** — a single-bog view used whenever the app is
  opened via Spotlight/Shortcuts/widget rather than by tapping through the
  home screen.
- **Interaction donation** — `LuckView`, `BrowseView`, and `BogDetailView` all
  call `IntentDonationManager.shared.donate(intent:)` when a bog is viewed by
  hand, so Siri/Spotlight/the widget's Smart Stack suggestion learn from
  regular in-app usage too, not only from intents run through the system.
- **Widget** ("Bog of the Day") — lives in `WidgetExtension_TO_ADD/`, kept
  separate from the main project because adding a new Xcode target safely
  needs Xcode's own wizard rather than a hand-edited project file. See
  `WidgetExtension_TO_ADD/README_ADD_WIDGET_TARGET.md` for the ~5-minute setup.
  Shows the day's bog, tap to open it in the app, and (medium size) a shuffle
  button for a random one — both wired to the same App Intents used by Siri.
  Also reports its relevance to the system via `RelevantIntentManager`, so it
  can surface in the Smart Stack / widget suggestions at the right time.

No new permissions beyond Photos add-only, no tracking, no analytics —
everything above uses Apple's own `AppIntents`, `WidgetKit`, `CoreSpotlight`,
and `Photos` frameworks, all built into iOS.

---

## Project structure

```
HouseOfBog_iOS/
├── HouseOfBog.xcodeproj/
└── HouseOfBog/
    ├── HouseOfBogApp.swift          App entry point
    ├── BogData.swift                50 bogs across 3 levels
    ├── GameState.swift              Level progression - sends only, no way back
    ├── BogDecisions.swift           Per-bog keep-or-send, locked once decided
    ├── BogEntity.swift              AppEntity/IndexedEntity — Spotlight + value representation
    ├── BogIntents.swift             ShowBogIntent, ShowRandomBogIntent
    ├── HouseOfBogShortcuts.swift    AppShortcutsProvider — Siri phrases
    ├── AppNavigator.swift           Shared navigation coordinator for intents
    ├── BogActionBar.swift           Keep/Send controls, reused everywhere a bog is shown
    ├── GameOverFallback.swift       Graceful screens for stale/expired links
    ├── PostcardViewModel.swift      Shared VM: image cache, share, save-to-Photos, haptics
    ├── PostcardView.swift           Postcard layout — dark mode aware, optional App Store promo
    ├── MainView.swift               Home screen + the ending
    ├── BrowseView.swift             Swipe / TabView paging through the current level
    ├── LuckView.swift               Random bog from the current level
    ├── BogDetailView.swift          Single bog — opened via intents/Spotlight
    ├── ShareSheet.swift             UIActivityViewController wrapper, with completion callback
    ├── PrivacyInfo.xcprivacy        Apple privacy manifest (required)
    ├── en.lproj/
    │   ├── Localizable.strings      All user-facing strings
    │   └── InfoPlist.strings        App display name
    ├── Base.lproj/
    │   └── LaunchScreen.storyboard  Launch screen with bg + app name
    └── Assets.xcassets/
        ├── AppIcon.appiconset/      All iOS icon sizes
        ├── MainBackground.imageset/ Home screen background
        └── i_0 … i_49.imageset/    50 bog images (PNG)

WidgetExtension_TO_ADD/              Widget source — see its own README
```

---

## What was improved in v2.1

### UX & feel
- **TabView paging** — Browse now uses native `TabView` with `.page` style, giving free swipe animation, bounce, and page dots
- **Page counter** — "3 of 13" shown below the dots so users know where they are
- **Swipe animation** — Luck screen uses `withAnimation(.easeInOut)` on bog transitions
- **Haptic feedback** — light tap on swipe/next, medium tap on share button
- **Share preview** — share sheet receives the rendered `UIImage` so recipients see the postcard directly in Messages, Mail, etc.
- **Accessibility** — all images have `.accessibilityLabel`, all buttons have `.accessibilityLabel` + `.accessibilityHint`, screen changes announce the new bog title via `.accessibilityValue`

### Performance
- **WebP images** — images are standard PNG - Xcode asset catalogs only support PNG/JPEG/HEIF/PDF, WebP is not valid despite earlier claims in this README (a mistake, corrected in v3.1)
- **NSCache image cache** — images loaded once and cached in `PostcardViewModel`; subsequent renders hit the cache
- ~~**Background rendering**~~ — an earlier version of this tried to render `ImageRenderer` on a detached background task to keep the main thread free. That's actually invalid: `ImageRenderer` isn't `Sendable` and is inherently tied to SwiftUI's main-thread view graph, so under Swift 6's strict concurrency checking this is a compile error, not just unnecessary. Fixed by calling `renderer.uiImage` directly on the main actor — this is also what Apple's own sample code does, since `ImageRenderer` was never designed to be used off it.
- **Shared ViewModel** — `PostcardViewModel` (@Observable) replaces duplicated `@State` + `prepareAndShare` code in both views
- **Dark mode** — `PostcardView` uses `Color(.systemBackground)` and `Color(.label)` / `Color(.secondaryLabel)` — adapts automatically

### App Store readiness
- **PrivacyInfo.xcprivacy** — required Apple privacy manifest (no data collected, no sensitive APIs)
- **Share text updated** — share message now says "App Store" not "Google Play"
- **Launch screen** — proper storyboard with background image and "The House of Bog" title
- **Localizable.strings** — all user-facing strings extracted; ready for additional languages
- **Version bumped** to 2.1, deployment target updated to iOS 17.0 (Swift @Observable requires 17+)

---

## Opening the project

1. Unzip `HouseOfBog_iOS.zip`
2. Double-click `HouseOfBog.xcodeproj`
3. In **Signing & Capabilities**, set your Apple Developer team
4. Press **⌘R** to run
5. (Optional) Add the widget target — see `WidgetExtension_TO_ADD/README_ADD_WIDGET_TARGET.md` (now includes an App Group step)

## Before App Store submission

1. **Replace the app icon** — put a 1024×1024 px PNG (no alpha, no rounded corners) at `Assets.xcassets/AppIcon.appiconset/icon_1024.png`
2. **Read through the translated titles** for bogs 21–49 in `BogData.swift` — flagged above, these are a first-pass translation and the wording matters
3. **Update the App Store URL** in `Localizable.strings` (`share_body` key), `PostcardViewModel.swift`, and `PostcardView.swift` (the `includePromo` footer text) once your app is live
4. **Mention the ending** in your App Store description — it has one, definitive, no replay; better that's expected than discovered as a surprise in a 1-star review
5. **Take screenshots** — minimum one each at 6.9" iPhone and 12.9" iPad Pro sizes
6. **Build with Xcode 26+** — required for all App Store submissions since April 28, 2026
7. **Archive** — Product → Archive → Distribute App → App Store Connect

