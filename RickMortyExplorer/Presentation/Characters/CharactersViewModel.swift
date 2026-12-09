import Foundation
import SwiftUI

@MainActor
final class CharactersViewModel: ObservableObject {
    enum UIState: Equatable {
        case idle
        case loading
        case content(items: [Character], isLoadingNextPage: Bool)
        case empty
        case error(message: String, items: [Character])

        var items: [Character] {
            switch self {
            case let .content(items, _), let .error(_, items):
                return items
            case .idle, .loading, .empty:
                return []
            }
        }
    }

    @Published private(set) var uiState: UIState = .idle
    @Published private(set) var query = ""

    private let repository: CharacterRepository
    private let favoritesStore: FavoritesStore
    private var requestTask: Task<Void, Never>?
    private var debounceTask: Task<Void, Never>?
    private var generation = 0
    private var currentPage = 0
    private var hasNextPage = true

    init(repository: CharacterRepository, favoritesStore: FavoritesStore) {
        self.repository = repository
        self.favoritesStore = favoritesStore
    }

    deinit {
        requestTask?.cancel()
        debounceTask?.cancel()
    }

    func loadIfNeeded() {
        guard case .idle = uiState else { return }
        startInitialLoad()
    }

    func updateQuery(_ newValue: String) {
        query = newValue
        debounceTask?.cancel()
        debounceTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: 300_000_000)
                guard !Task.isCancelled else { return }
                self?.startInitialLoad()
            } catch {
            }
        }
    }

    func refresh() async {
        requestTask?.cancel()
        generation += 1
        let token = generation
        await fetchFirstPage(token: token)
    }

    func loadNextPageIfNeeded(currentItem: Character) {
        guard currentItem.id == uiState.items.last?.id,
              hasNextPage,
              requestTask == nil
        else { return }

        let items = uiState.items
        uiState = .content(items: items, isLoadingNextPage: true)
        currentPage += 1
        let token = generation
        let page = currentPage
        requestTask = Task { [weak self] in
            await self?.fetchPage(page: page, token: token, replacing: false)
        }
    }

    func retry() {
        startInitialLoad()
    }

    func isFavorite(_ character: Character) -> Bool {
        favoritesStore.contains(character)
    }

    func toggleFavorite(_ character: Character) {
        favoritesStore.toggle(character)
        objectWillChange.send()
    }

    func refreshFavorites() {
        objectWillChange.send()
    }

    private func startInitialLoad() {
        requestTask?.cancel()
        generation += 1
        let token = generation
        currentPage = 0
        hasNextPage = true
        uiState = .loading
        requestTask = Task { [weak self] in
            await self?.fetchFirstPage(token: token)
        }
    }

    private func fetchFirstPage(token: Int) async {
        await fetchPage(page: 1, token: token, replacing: true)
    }

    private func fetchPage(page: Int, token: Int, replacing: Bool) async {
        defer {
            if token == generation {
                requestTask = nil
            }
        }

        do {
            if page >= 2 {
                try await Task.sleep(nanoseconds: 1_500_000_000)
            }

            let response = try await repository.fetchCharacters(page: page, name: query)
            guard token == generation, !Task.isCancelled else { return }

            hasNextPage = response.hasNextPage
            currentPage = page
            let items = replacing ? response.items : merge(uiState.items, with: response.items)
            uiState = items.isEmpty ? .empty : .content(items: items, isLoadingNextPage: false)
        } catch is CancellationError {
        } catch {
            guard token == generation else { return }
            let items = replacing ? [] : uiState.items
            uiState = .error(message: error.localizedDescription, items: items)
            AppLogger.presentation.error("Character loading failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func merge(_ current: [Character], with newItems: [Character]) -> [Character] {
        var seen = Set(current.map(\.id))
        return current + newItems.filter { seen.insert($0.id).inserted }
    }
}

