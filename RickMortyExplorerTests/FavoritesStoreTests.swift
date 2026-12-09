import XCTest
@testable import RickMortyExplorer

@MainActor
final class FavoritesStoreTests: XCTestCase {
    func testTogglePersistsAndRemovesFavorite() {
        let store = InMemoryFavoritesStore()
        let character = makeCharacter()

        XCTAssertFalse(store.contains(character))
        store.toggle(character)
        XCTAssertTrue(store.contains(character))
        XCTAssertEqual(store.all(), [character])
        store.toggle(character)
        XCTAssertFalse(store.contains(character))
    }
}

