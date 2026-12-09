import XCTest
@testable import RickMortyExplorer

@MainActor
final class CharactersViewModelTests: XCTestCase {
    func testLoadSuccessShowsContent() async {
        let repository = StubCharacterRepository()
        repository.responses = [.success(CharacterPage(items: [makeCharacter()], hasNextPage: false))]
        let viewModel = CharactersViewModel(repository: repository, favoritesStore: InMemoryFavoritesStore())

        viewModel.loadIfNeeded()
        await waitUntil { repository.requests.count == 1 }

        XCTAssertEqual(viewModel.uiState, .content(items: [makeCharacter()], isLoadingNextPage: false))
    }

    func testEmptyResponseShowsEmptyState() async {
        let repository = StubCharacterRepository()
        repository.responses = [.success(CharacterPage(items: [], hasNextPage: false))]
        let viewModel = CharactersViewModel(repository: repository, favoritesStore: InMemoryFavoritesStore())

        viewModel.loadIfNeeded()
        await waitUntil { repository.requests.count == 1 }

        XCTAssertEqual(viewModel.uiState, .empty)
    }

    func testPaginationRequestsNextPageOnlyForLastItem() async {
        let repository = StubCharacterRepository()
        repository.responses = [
            .success(CharacterPage(items: [makeCharacter(id: 1)], hasNextPage: true)),
            .success(CharacterPage(items: [makeCharacter(id: 2, name: "Morty")], hasNextPage: false))
        ]
        let viewModel = CharactersViewModel(repository: repository, favoritesStore: InMemoryFavoritesStore())

        viewModel.loadIfNeeded()
        await waitUntil { repository.requests.count == 1 }
        viewModel.loadNextPageIfNeeded(currentItem: makeCharacter(id: 999))
        viewModel.loadNextPageIfNeeded(currentItem: makeCharacter(id: 1))
        await waitUntil { repository.requests.count == 2 }

        XCTAssertEqual(repository.requests.map(\.page), [1, 2])
        XCTAssertEqual(viewModel.uiState.items.map(\.id), [1, 2])
    }

    func testQueryIsPassedToRepositoryAfterDebounce() async {
        let repository = StubCharacterRepository()
        repository.responses = [.success(CharacterPage(items: [], hasNextPage: false))]
        let viewModel = CharactersViewModel(repository: repository, favoritesStore: InMemoryFavoritesStore())

        viewModel.updateQuery("Morty")
        await waitUntil { repository.requests.count == 1 }

        XCTAssertEqual(repository.requests.first?.name, "Morty")
    }

    private func waitUntil(
        timeout: TimeInterval = 2,
        condition: @escaping @MainActor () -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() && Date() < deadline {
            await Task.yield()
        }
        XCTAssertTrue(condition())
    }
}

