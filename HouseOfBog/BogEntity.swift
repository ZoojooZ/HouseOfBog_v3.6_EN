import AppIntents
import CoreSpotlight
import UIKit

/// Value representation of a single postcard, exposed to the whole App Intents
/// system: Siri, Shortcuts, Spotlight search, and widgets all work with this
/// type rather than the app's internal `BogImage` struct directly.
struct BogEntity: AppEntity, IndexedEntity, Identifiable {

    let id: Int
    let title: String
    let assetName: String

    init(_ bog: BogImage) {
        self.id = bog.id
        self.title = bog.title
        self.assetName = bog.assetName
    }

    // MARK: - AppEntity

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Bog", numericFormat: "\(placeholder: .int) bogs")
    }

    static var defaultQuery = BogEntityQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "The House of Bog",
            image: .init(named: assetName)
        )
    }

    // MARK: - IndexedEntity (Spotlight)

    /// Lets the system index every bog for search in Spotlight without any
    /// separate CSSearchableIndex bookkeeping — App Intents does it
    /// automatically for any AppEntity that also conforms to IndexedEntity.
    var attributeSet: CSSearchableItemAttributeSet {
        let set = CSSearchableItemAttributeSet(contentType: .image)
        set.title = title
        set.contentDescription = "A House of Bog postcard — swipe to view, or share it as a card."
        return set
    }
}

extension BogImage {
    var asEntity: BogEntity { BogEntity(self) }
}

/// Resolves BogEntity values for Siri disambiguation, Shortcuts' entity picker,
/// and Spotlight search-by-title.
struct BogEntityQuery: EntityQuery, EntityStringQuery {

    func entities(for identifiers: [BogEntity.ID]) async throws -> [BogEntity] {
        allBogs
            .filter { identifiers.contains($0.id) }
            .map { $0.asEntity }
    }

    /// Shown as the picker list when someone builds a Shortcut and taps the
    /// "Bog" parameter without having a specific one in mind yet. Only
    /// offers bogs from the current level — there's no going back, so
    /// there's no point suggesting ones that are already gone.
    func suggestedEntities() async throws -> [BogEntity] {
        GameState.shared.availableBogs.map { $0.asEntity }
    }

    /// Powers "show [title] in House of Bog" style Siri requests, and
    /// Spotlight's search-as-you-type. Scoped to the current level for the
    /// same reason as suggestedEntities().
    func entities(matching string: String) async throws -> [BogEntity] {
        GameState.shared.availableBogs
            .filter { $0.title.localizedCaseInsensitiveContains(string) }
            .map { $0.asEntity }
    }
}
