import XCTest
@testable import Fetcher

struct DataResponseMock: Codable {
    let data: String
}

final class FetcherTests: XCTestCase {
    let fetcher = Fetcher.mock

    func testSuccesfulDecoding() async throws {
        let dataResponse: DataResponseMock = try await fetcher.fetch(FetcherAPIURL.getData)
        XCTAssertEqual(dataResponse.data, "abc123")
    }

    func testLogout() async throws {
        do {
            _ = try await fetcher.fetch(FetcherAPIURL.logout)
            XCTFail("Response should be empty but the HTTP 401 code should be handled and the user should be logged out")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "User logged out")
        }
    }

    func testTokenRefresh() async throws {
        let token: Token = try await fetcher.fetch(FetcherAPIURL.refreshToken)
        XCTAssertEqual(token.accessToken, "abc123")
        XCTAssertEqual(token.expiresIn, 3600000)
        XCTAssertEqual(token.refreshToken, "123abc")
        XCTAssertEqual(token.refreshExpiresIn, 86400000)
        XCTAssertEqual(token.tokenType, "bearer")
    }

    func testHTTPCodeMatching() async throws {
        let matched = try await fetcher.matchHTTPCode(FetcherAPIURL.create, code: 201)
        XCTAssertTrue(matched)
    }

    func testFetchingBoth() async throws {
        typealias BothResponse = (first: DataResponseMock, second: DataResponseMock)
        let response: BothResponse = try await fetcher.fetchBoth(FetcherAPIURL.getData, FetcherAPIURL.getData)
        XCTAssertEqual(response.first.data, response.second.data)
    }

    func testFetchingBoth3() async throws {
        typealias BothResponse = (first: DataResponseMock, second: DataResponseMock, third: DataResponseMock)
        let response: BothResponse = try await fetcher.fetchBoth(
            FetcherAPIURL.getData,
            FetcherAPIURL.getData,
            FetcherAPIURL.getData
        )
        XCTAssertEqual(response.first.data, response.second.data)
        XCTAssertEqual(response.second.data, response.third.data)
    }
}
