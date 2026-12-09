import Foundation

enum HTTPStatusCode: Int, Sendable {
    case ok = 200
    case badRequest = 400
    case unauthorized = 401
    case forbidden = 403
    case notFound = 404
    case tooManyRequests = 429
    case internalServerError = 500
    case badGateway = 502
    case serviceUnavailable = 503
    case gatewayTimeout = 504

    static func isSuccess(_ statusCode: Int) -> Bool {
        (200...299).contains(statusCode)
    }

    static func isServerError(_ statusCode: Int) -> Bool {
        (500...599).contains(statusCode)
    }
}

