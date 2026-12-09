import SwiftUI

@main
struct RickMortyExplorerApp: App {
    private let container: AppContainer

    init() {
        do {
            container = try AppContainer()
        } catch {
            container = AppContainer.makeInMemoryFallback()
        }
    }

    var body: some Scene {
        WindowGroup {
            LaunchView(container: container)
        }
    }
}

@MainActor
final class AppContainer {
    let repository: CharacterRepository
    let favoritesStore: FavoritesStore

    init() throws {
        let dataSource = URLSessionCharacterDataSource()
        repository = RemoteCharacterRepository(dataSource: dataSource)
        favoritesStore = try SwiftDataFavoritesStore()
    }

    private init(repository: CharacterRepository, favoritesStore: FavoritesStore) {
        self.repository = repository
        self.favoritesStore = favoritesStore
    }

    static func makeInMemoryFallback() -> AppContainer {
        AppContainer(
            repository: RemoteCharacterRepository(dataSource: URLSessionCharacterDataSource()),
            favoritesStore: InMemoryFavoritesStore()
        )
    }
}

