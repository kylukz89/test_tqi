import Foundation

protocol CharacterRepository {
    func fetchCharacters(page: Int, name: String) async throws -> CharacterPage
}

final class RemoteCharacterRepository: CharacterRepository {
    private let dataSource: CharacterDataSource

    init(dataSource: CharacterDataSource) {
        self.dataSource = dataSource
    }

    func fetchCharacters(page: Int, name: String) async throws -> CharacterPage {
        try await dataSource.fetchCharacters(page: page, name: name)
    }
}

