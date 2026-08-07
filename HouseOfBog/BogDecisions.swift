import Foundation
import Observation

/// For any given bog, the choice is Keep or Send — never both. Once decided,
/// it's locked for that specific bog, permanently. There's no limit on how
/// many *different* bogs you can act on though — only sending counts toward
/// GameState's level progression, so keeping is always free and unlimited.
enum CardChoice: String, Codable {
    case kept
    case sent
}

@Observable
final class BogDecisions {
    static let shared = BogDecisions()

    private let storageKey = "com.zoojooz.hob.bogDecisions.v1"
    private(set) var decisions: [Int: CardChoice] = [:]

    private init() {
        load()
    }

    func decision(for bogID: Int) -> CardChoice? {
        decisions[bogID]
    }

    /// Locks in Keep or Send for one bog. Ignored if already decided.
    @discardableResult
    func recordDecision(_ choice: CardChoice, for bogID: Int) -> Bool {
        guard decisions[bogID] == nil else { return false }
        decisions[bogID] = choice
        save()
        return true
    }

    private func save() {
        if let data = try? JSONEncoder().encode(decisions) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let saved = try? JSONDecoder().decode([Int: CardChoice].self, from: data)
        else { return }
        decisions = saved
    }
}
