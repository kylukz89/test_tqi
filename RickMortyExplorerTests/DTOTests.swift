import XCTest
@testable import RickMortyExplorer

final class DTOTests: XCTestCase {
    func testCharacterDTOMapsToDomain() throws {
        let data = Data("{\"id\":1,\"name\":\"Rick Sanchez\",\"status\":\"Alive\",\"species\":\"Human\",\"type\":\"\",\"gender\":\"Male\",\"origin\":{\"name\":\"Earth\"},\"location\":{\"name\":\"Citadel of Ricks\"},\"image\":\"https://example.com/rick.png\"}".utf8)

        let character = try JSONDecoder().decode(CharacterDTO.self, from: data).toDomain

        XCTAssertEqual(character.id, 1)
        XCTAssertEqual(character.origin, "Earth")
        XCTAssertEqual(character.location, "Citadel of Ricks")
    }
}

