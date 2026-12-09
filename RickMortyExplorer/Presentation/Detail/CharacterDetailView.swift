import SwiftUI

struct CharacterDetailView: View {
    let character: Character
    @ObservedObject private var viewModel: CharacterDetailViewModel

    init(character: Character, favoritesStore: FavoritesStore) {
        self.character = character
        _viewModel = ObservedObject(
            wrappedValue: CharacterDetailViewModel(
                character: character,
                favoritesStore: favoritesStore
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CharacterImageView(
                    url: character.imageURL,
                    width: nil,
                    height: 280,
                    cornerRadius: DesignTokens.cardCornerRadius
                )
                .frame(maxWidth: .infinity)

                HStack(alignment: .firstTextBaseline) {
                    Text(character.name)
                        .font(.largeTitle.bold())
                    Spacer()
                    FavoriteButton(isFavorite: viewModel.isFavorite, action: toggleFavorite)
                }

                CharacterDetailFieldsView(character: character)
            }
            .padding()
        }
        .navigationTitle(AppStrings.Navigation.details)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleFavorite() {
        viewModel.toggleFavorite()
    }
}

@MainActor
final class CharacterDetailViewModel: ObservableObject {
    @Published private(set) var isFavorite: Bool
    private let character: Character
    private let favoritesStore: FavoritesStore

    init(character: Character, favoritesStore: FavoritesStore) {
        self.character = character
        self.favoritesStore = favoritesStore
        isFavorite = favoritesStore.contains(character)
    }

    func toggleFavorite() {
        favoritesStore.toggle(character)
        isFavorite = favoritesStore.contains(character)
    }
}

