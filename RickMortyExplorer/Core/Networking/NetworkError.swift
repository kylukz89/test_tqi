import Foundation

enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case rateLimited
    case httpStatus(Int)
    case decoding
    case transport(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return AppStrings.Network.invalidURL
        case .invalidResponse:
            return AppStrings.Network.invalidResponse
        case .rateLimited:
            return AppStrings.Network.rateLimited
        case let .httpStatus(status):
            return String(format: AppStrings.Network.httpStatusFormat, status)
        case .decoding:
            return AppStrings.Network.decoding
        case let .transport(message):
            return message
        }
    }
}

