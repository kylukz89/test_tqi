import Foundation

#if SWIFTDATA_ENABLED
import SwiftData

@Model
final class FavoriteCharacterRecord {
    @Attribute(.unique) var id: Int
    var name: String
    var status: String
    var species: String
    var type: String
    var gender: String
    var origin: String
    var location: String
    var imageURLString: String?

    init(character: Character) {
        id = character.id
        name = character.name
        status = character.status
        species = character.species
        type = character.type
        gender = character.gender
        origin = character.origin
        location = character.location
        imageURLString = character.imageURL?.absoluteString
    }

    func toDomain() -> Character {
        Character(id: id, name: name, status: status, species: species, type: type,
                  gender: gender, origin: origin, location: location,
                  imageURL: imageURLString.flatMap(URL.init(string:)))
    }
}

@MainActor
final class SwiftDataFavoritesStore: FavoritesStore {
    private let modelContext: ModelContext

    init(inMemory: Bool = false) throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        let container = try ModelContainer(for: FavoriteCharacterRecord.self,
                                           configurations: configuration)
        modelContext = ModelContext(container)
    }

    func all() -> [Character] {
        let descriptor = FetchDescriptor<FavoriteCharacterRecord>(
            sortBy: [SortDescriptor(\.name)]
        )
        return (try? modelContext.fetch(descriptor).map { $0.toDomain() }) ?? []
    }

    func contains(_ character: Character) -> Bool {
        let id = character.id
        var descriptor = FetchDescriptor<FavoriteCharacterRecord>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        return (try? modelContext.fetch(descriptor).isEmpty == false) ?? false
    }

    func toggle(_ character: Character) {
        let id = character.id
        var descriptor = FetchDescriptor<FavoriteCharacterRecord>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        if let existing = try? modelContext.fetch(descriptor).first, let existing {
            modelContext.delete(existing)
        } else {
            modelContext.insert(FavoriteCharacterRecord(character: character))
        }
        try? modelContext.save()
    }
}
#else

private struct PersistedCharacter: Codable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: String
    let location: String
    let imageURL: String?

    init(_ character: Character) {
        id = character.id
        name = character.name
        status = character.status
        species = character.species
        type = character.type
        gender = character.gender
        origin = character.origin
        location = character.location
        imageURL = character.imageURL?.absoluteString
    }

    var domain: Character {
        Character(id: id, name: name, status: status, species: species, type: type,
                  gender: gender, origin: origin, location: location,
                  imageURL: imageURL.flatMap(URL.init(string:)))
    }
}

@MainActor
final class SwiftDataFavoritesStore: FavoritesStore {
    private let defaults: UserDefaults
    private let key = "favorite.characters"

    init(inMemory: Bool = false) throws {
        defaults = inMemory ? UserDefaults(suiteName: UUID().uuidString)! : .standard
    }

    func all() -> [Character] {
        guard let data = defaults.data(forKey: key),
              let persisted = try? JSONDecoder().decode([PersistedCharacter].self, from: data)
        else { return [] }
        return persisted.map(\.domain).sorted { $0.name < $1.name }
    }

    func contains(_ character: Character) -> Bool {
        all().contains { $0.id == character.id }
    }

    func toggle(_ character: Character) {
        var favorites = all()
        if let index = favorites.firstIndex(where: { $0.id == character.id }) {
            favorites.remove(at: index)
        } else {
            favorites.append(character)
        }
        guard let data = try? JSONEncoder().encode(favorites.map(PersistedCharacter.init)) else { return }
        defaults.set(data, forKey: key)
    }
}
#endif

@MainActor
final class InMemoryFavoritesStore: FavoritesStore {
    private var records: [Int: Character] = [:]

    func all() -> [Character] {
        records.values.sorted { $0.name < $1.name }
    }

    func contains(_ character: Character) -> Bool {
        records[character.id] != nil
    }

    func toggle(_ character: Character) {
        if records.updateValue(character, forKey: character.id) != nil {
            records.removeValue(forKey: character.id)
        }
    }
}
