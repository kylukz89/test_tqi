import Foundation

protocol CharacterDataSource {
    func fetchCharacters(page: Int, name: String) async throws -> CharacterPage
}

final class URLSessionCharacterDataSource: CharacterDataSource {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func fetchCharacters(page: Int, name: String) async throws -> CharacterPage {
        let request = try CharacterEndpoint.makeRequest(page: page, name: name)
        var attempt = 0

        while true {
            do {
                AppLogger.network.debug("Fetching characters page \(page, privacy: .public)")
                let (data, response) = try await session.data(for: request)
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }

                if httpResponse.statusCode == HTTPStatusCode.notFound.rawValue,
                   !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    return CharacterPage(items: [], hasNextPage: false)
                }

                if httpResponse.statusCode == HTTPStatusCode.tooManyRequests.rawValue {
                    if attempt == 0, let retryAfter = retryAfterInterval(from: httpResponse), retryAfter <= 3 {
                        attempt += 1
                        try await Task.sleep(nanoseconds: UInt64(retryAfter * 1_000_000_000))
                        continue
                    }
                    AppLogger.network.notice("Character request was rate limited")
                    throw NetworkError.rateLimited
                }

                guard HTTPStatusCode.isSuccess(httpResponse.statusCode) else {
                    if attempt == 0, HTTPStatusCode.isServerError(httpResponse.statusCode) {
                        attempt += 1
                        try await retryDelay()
                        continue
                    }
                    throw NetworkError.httpStatus(httpResponse.statusCode)
                }

                do {
                    return try decoder.decode(CharacterPageDTO.self, from: data).toDomain()
                } catch {
                    AppLogger.network.error("Character response decoding failed: \(error.localizedDescription, privacy: .public)")
                    throw NetworkError.decoding
                }
            } catch is CancellationError {
                throw CancellationError()
            } catch let error as NetworkError {
                throw error
            } catch let error as URLError {
                guard attempt == 0, isRetryable(error) else {
                    throw NetworkError.transport(error.localizedDescription)
                }
                attempt += 1
                try await retryDelay()
            } catch {
                throw NetworkError.transport(error.localizedDescription)
            }
        }
    }

    private func isRetryable(_ error: URLError) -> Bool {
        [.timedOut, .cannotFindHost, .cannotConnectToHost, .networkConnectionLost].contains(error.code)
    }

    private func retryDelay() async throws {
        try await Task.sleep(nanoseconds: 150_000_000)
    }

    private func retryAfterInterval(from response: HTTPURLResponse) -> TimeInterval? {
        guard let value = response.value(forHTTPHeaderField: "Retry-After") else {
            return nil
        }
        return TimeInterval(value)
    }
}

