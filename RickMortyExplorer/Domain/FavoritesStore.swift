import Foundation

@MainActor
protocol FavoritesStore: AnyObject {
    func all() -> [Character]
    func contains(_ character: Character) -> Bool
    func toggle(_ character: Character)
}

