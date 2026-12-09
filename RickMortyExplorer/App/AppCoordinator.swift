import SwiftUI

@MainActor
final class AppCoordinator: ObservableObject {
    enum Route: Hashable {
        case character(Character)
    }

    @Published var path: [Route] = []
    let charactersViewModel: CharactersViewModel
    let favoritesViewModel: FavoritesViewModel

    private let favoritesStore: FavoritesStore

    init(repository: CharacterRepository, favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
        charactersViewModel = CharactersViewModel(repository: repository, favoritesStore: favoritesStore)
        favoritesViewModel = FavoritesViewModel(store: favoritesStore)
    }

    func showDetails(for character: Character) {
        path.append(.character(character))
    }

    @ViewBuilder
    func destination(for route: Route) -> some View {
        switch route {
        case let .character(character):
            CharacterDetailView(
                character: character,
                favoritesStore: favoritesStore
            )
        }
    }
}

