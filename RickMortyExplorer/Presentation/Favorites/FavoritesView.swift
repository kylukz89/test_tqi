import SwiftUI

struct FavoritesView: View {
    @ObservedObject var viewModel: FavoritesViewModel
    let onSelect: (Character) -> Void

    var body: some View {
        Group {
            if viewModel.characters.isEmpty {
                EmptyStateView(title: AppStrings.Characters.noFavorites, systemImage: "star")
            } else {
                List {
                    ForEach(viewModel.characters) { character in
                        Button {
                            onSelect(character)
                        } label: {
                            CharacterRowView(character: character, isFavorite: true)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        offsets.map { viewModel.characters[$0] }.forEach(viewModel.remove)
                    }
                }
                .listStyle(.plain)
            }
        }
        .task { viewModel.load() }
        .onAppear { viewModel.load() }
    }
}

