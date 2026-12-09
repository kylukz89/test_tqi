import XCTest
@testable import RickMortyExplorer

final class HTTPStatusCodeTests: XCTestCase {
    func testKnownStatusCodeRawValues() {
        XCTAssertEqual(HTTPStatusCode.notFound.rawValue, 404)
        XCTAssertEqual(HTTPStatusCode.internalServerError.rawValue, 500)
    }

    func testSuccessAndServerErrorRanges() {
        XCTAssertTrue(HTTPStatusCode.isSuccess(HTTPStatusCode.ok.rawValue))
        XCTAssertTrue(HTTPStatusCode.isServerError(HTTPStatusCode.serviceUnavailable.rawValue))
        XCTAssertFalse(HTTPStatusCode.isSuccess(HTTPStatusCode.notFound.rawValue))
    }
}

