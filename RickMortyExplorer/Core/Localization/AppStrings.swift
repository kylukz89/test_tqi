import Foundation

enum AppStrings {
    enum Navigation {
        static let characters = String(localized: "navigation.characters")
        static let favorites = String(localized: "navigation.favorites")
        static let appTitle = String(localized: "navigation.appTitle")
        static let details = String(localized: "navigation.details")
    }

    enum Characters {
        static let searchPrompt = String(localized: "characters.searchPrompt")
        static let noResults = String(localized: "characters.noResults")
        static let noFavorites = String(localized: "characters.noFavorites")
        static let metadataFormat = String(localized: "characters.metadataFormat")
        static let loading = String(localized: "characters.loading")
        static let loadingMore = String(localized: "characters.loadingMore")
        static let loadingMoreAccessibility = String(localized: "characters.loadingMoreAccessibility")
        static let retryLoadingMore = String(localized: "characters.retryLoadingMore")
        static let clearSearch = String(localized: "characters.clearSearch")
        static let favorite = String(localized: "characters.favorite")
        static let addFavorite = String(localized: "characters.addFavorite")
        static let removeFavorite = String(localized: "characters.removeFavorite")
    }

    enum Details {
        static let status = String(localized: "details.status")
        static let species = String(localized: "details.species")
        static let gender = String(localized: "details.gender")
        static let origin = String(localized: "details.origin")
        static let lastKnownLocation = String(localized: "details.lastKnownLocation")
        static let unknown = String(localized: "details.unknown")
    }

    enum Errors {
        static let somethingWentWrong = String(localized: "errors.somethingWentWrong")
        static let tryAgain = String(localized: "errors.tryAgain")
    }

    enum Network {
        static let invalidURL = String(localized: "network.invalidURL")
        static let invalidResponse = String(localized: "network.invalidResponse")
        static let rateLimited = String(localized: "network.rateLimited")
        static let decoding = String(localized: "network.decoding")
        static let httpStatusFormat = String(localized: "network.httpStatusFormat")
    }
}

