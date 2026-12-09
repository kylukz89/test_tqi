import SwiftUI

struct CharactersView: View {
    @ObservedObject var viewModel: CharactersViewModel
    let onSelect: (Character) -> Void

    var body: some View {
        VStack(spacing: 0) {
            SearchBarView(
                text: Binding(
                    get: { viewModel.query },
                    set: viewModel.updateQuery
                ),
                placeholder: AppStrings.Characters.searchPrompt
            )

            Group {
                switch viewModel.uiState {
                case .idle, .loading:
                    LoadingView()
                case .empty:
                    EmptyStateView(title: AppStrings.Characters.noResults, systemImage: "magnifyingglass")
                case let .error(message, items):
                    if items.isEmpty {
                        ErrorStateView(message: message, retry: viewModel.retry)
                    } else {
                        characterList(items: items, showsPaginationError: true)
                    }
                case let .content(items, isLoadingNextPage):
                    characterList(items: items, isLoadingNextPage: isLoadingNextPage)
                }
            }
        }
        .refreshable { await viewModel.refresh() }
        .task { viewModel.loadIfNeeded() }
        .onAppear { viewModel.refreshFavorites() }
    }

    @ViewBuilder
    private func characterList(items: [Character], isLoadingNextPage: Bool = false, showsPaginationError: Bool = false) -> some View {
        List {
            ForEach(items) { character in
                Button {
                    onSelect(character)
                } label: {
                    CharacterRowView(character: character, isFavorite: viewModel.isFavorite(character))
                }
                .buttonStyle(.plain)
                .onAppear {
                    viewModel.loadNextPageIfNeeded(currentItem: character)
                }
            }

            if isLoadingNextPage {
                HStack {
                    Spacer()
                    ProgressView(AppStrings.Characters.loadingMore)
                    Spacer()
                }
                .accessibilityLabel(AppStrings.Characters.loadingMoreAccessibility)
            } else if showsPaginationError {
                Button(AppStrings.Characters.retryLoadingMore, action: viewModel.retry)
                    .frame(maxWidth: .infinity)
            }
        }
        .listStyle(.plain)
    }
}

struct CharacterRowView: View {
    let character: Character
    let isFavorite: Bool

    var body: some View {
        HStack(spacing: 12) {
            CharacterImageView(
                url: character.imageURL,
                width: 64,
                height: 64,
                cornerRadius: 12
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(character.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(String(format: AppStrings.Characters.metadataFormat, character.species, character.status))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isFavorite {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                    .accessibilityLabel(AppStrings.Characters.favorite)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

