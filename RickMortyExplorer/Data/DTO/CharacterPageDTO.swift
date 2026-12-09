import Foundation

struct CharacterPageDTO: Decodable {
    let info: PageInfoDTO
    let results: [CharacterDTO]

    func toDomain() -> CharacterPage {
        CharacterPage(
            items: results.map(\.toDomain),
            hasNextPage: info.next != nil
        )
    }
}

struct PageInfoDTO: Decodable {
    let next: String?
}

struct CharacterDTO: Decodable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: NamedResourceDTO
    let location: NamedResourceDTO
    let image: String

    var toDomain: Character {
        Character(
            id: id,
            name: name,
            status: status,
            species: species,
            type: type,
            gender: gender,
            origin: origin.name,
            location: location.name,
            imageURL: URL(string: image)
        )
    }
}

struct NamedResourceDTO: Decodable {
    let name: String
}

