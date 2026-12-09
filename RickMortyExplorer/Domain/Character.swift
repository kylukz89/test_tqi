import Foundation

struct Character: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: String
    let location: String
    let imageURL: URL?
}

struct CharacterPage: Sendable {
    let items: [Character]
    let hasNextPage: Bool
}

