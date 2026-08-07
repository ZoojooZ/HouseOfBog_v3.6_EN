import Foundation
import Observation

/// Tracks progression through the House of Bog.
///
/// Level 1 → 2 after any 3 sends (doesn't matter which bogs).
/// Level 2 → 3 once every Level 2 bog has been sent at least once.
/// Level 3 → Game Over once every Level 3 bog has been sent at least once.
///
/// There is no way back. Once a level advances, that level's bogs are gone
/// — not shown in Browse/Luck, not offered by Siri/Shortcuts/Spotlight, not
/// shown by the widget. This is deliberate; it's the whole point.
@Observable
final class GameState {
    static let shared = GameState()

    private static let appGroupID = "group.com.zoojooz.hob"
    /// Falls back to .standard if the App Group isn't set up yet in Xcode
    /// (Signing & Capabilities → App Groups, added to *both* the app and
    /// widget targets with the same group ID) — so this still works before
    /// that's configured, just without the widget being able to see the
    /// current level yet.
    private let defaults: UserDefaults = UserDefaults(suiteName: GameState.appGroupID) ?? .standard

    private enum Keys {
        static let totalSends = "com.zoojooz.hob.totalSends"
        static let level2SentIDs = "com.zoojooz.hob.level2SentIDs"
        static let level3SentIDs = "com.zoojooz.hob.level3SentIDs"
        static let currentLevel = "com.zoojooz.hob.currentLevel"
    }

    private(set) var totalSends: Int
    private(set) var level2SentIDs: [Int]
    private(set) var level3SentIDs: [Int]
    private(set) var currentLevel: Int

    private init() {
        totalSends = defaults.integer(forKey: Keys.totalSends)
        level2SentIDs = defaults.array(forKey: Keys.level2SentIDs) as? [Int] ?? []
        level3SentIDs = defaults.array(forKey: Keys.level3SentIDs) as? [Int] ?? []
        currentLevel = (defaults.object(forKey: Keys.currentLevel) as? Int) ?? 1
    }

    var availableBogs: [BogImage] {
        switch currentLevel {
        case 1: return level1Bogs
        case 2: return level2Bogs
        case 3: return level3Bogs
        default: return level3Bogs
        }
    }

    var isGameOver: Bool { currentLevel > 3 }

    /// Call only once a send has actually completed — not on cancel. Keeping
    /// (saving to Photos) never calls this; only sending moves you forward.
    func recordSend(bogID: Int) {
        switch currentLevel {
        case 1:
            totalSends += 1
            defaults.set(totalSends, forKey: Keys.totalSends)
            if totalSends >= 3 {
                advance(to: 2)
            }

        case 2:
            guard !level2SentIDs.contains(bogID) else { return }
            level2SentIDs.append(bogID)
            defaults.set(level2SentIDs, forKey: Keys.level2SentIDs)
            if level2SentIDs.count >= level2Bogs.count {
                advance(to: 3)
            }

        case 3:
            guard !level3SentIDs.contains(bogID) else { return }
            level3SentIDs.append(bogID)
            defaults.set(level3SentIDs, forKey: Keys.level3SentIDs)
            if level3SentIDs.count >= level3Bogs.count {
                advance(to: 4)
            }

        default:
            break
        }
    }

    private func advance(to level: Int) {
        currentLevel = level
        defaults.set(level, forKey: Keys.currentLevel)
    }
}
