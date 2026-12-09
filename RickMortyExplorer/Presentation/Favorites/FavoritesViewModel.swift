import Foundation
import SwiftUI

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var characters: [Character] = []
    private let store: FavoritesStore

    init(store: FavoritesStore) {
        self.store = store
    }

    func load() {
        characters = store.all()
    }

    func remove(_ character: Character) {
        store.toggle(character)
        load()
    }
}

