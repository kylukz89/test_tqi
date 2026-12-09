import Foundation
@testable import RickMortyExplorer

final class StubCharacterRepository: CharacterRepository {
    var responses: [Result<CharacterPage, Error>] = []
    private(set) var requests: [(page: Int, name: String)] = []

    func fetchCharacters(page: Int, name: String) async throws -> CharacterPage {
        requests.append((page, name))
        guard !responses.isEmpty else { return CharacterPage(items: [], hasNextPage: false) }
        return try responses.removeFirst().get()
    }
}

struct TestError: LocalizedError {
    var errorDescription: String? { "Test error" }
}

func makeCharacter(id: Int = 1, name: String = "Rick Sanchez") -> Character {
    Character(
        id: id,
        name: name,
        status: "Alive",
        species: "Human",
        type: "",
        gender: "Male",
        origin: "Earth",
        location: "Earth",
        imageURL: URL(string: "https://example.com/\(id).png")
    )
}

