import SwiftUI

struct AppRootView: View {
    @StateObject private var coordinator: AppCoordinator

    init(container: AppContainer) {
        _coordinator = StateObject(
            wrappedValue: AppCoordinator(
                repository: container.repository,
                favoritesStore: container.favoritesStore
            )
        )
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            TabView {
                CharactersView(viewModel: coordinator.charactersViewModel) { character in
                    coordinator.showDetails(for: character)
                }
                .tabItem {
                    Label(AppStrings.Navigation.characters, systemImage: "person.3.fill")
                }

                FavoritesView(viewModel: coordinator.favoritesViewModel) { character in
                    coordinator.showDetails(for: character)
                }
                .tabItem {
                    Label(AppStrings.Navigation.favorites, systemImage: "star.fill")
                }
            }
            .navigationTitle(AppStrings.Navigation.appTitle)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: AppCoordinator.Route.self) { route in
                coordinator.destination(for: route)
            }
        }
        .tint(DesignTokens.accent)
    }
}

