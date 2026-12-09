import XCTest
@testable import RickMortyExplorer

final class NetworkErrorTests: XCTestCase {
    func testRateLimitedErrorUsesFriendlyLocalizedMessage() {
        let error = NetworkError.rateLimited

        XCTAssertEqual(error.errorDescription, AppStrings.Network.rateLimited)
        XCTAssertFalse(error.errorDescription?.contains("429") == true)
    }
}
