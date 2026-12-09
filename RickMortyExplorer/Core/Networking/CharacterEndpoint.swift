import Foundation

enum CharacterEndpoint {
    private static let baseURL = URL(string: "https://rickandmortyapi.com/api/character")!

    static func makeRequest(page: Int, name: String) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL
        }

        var queryItems = [URLQueryItem(name: "page", value: String(page))]
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !normalizedName.isEmpty {
            queryItems.append(URLQueryItem(name: "name", value: normalizedName))
        }
        components.queryItems = queryItems

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}

