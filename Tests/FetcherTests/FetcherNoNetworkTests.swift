//
//  FetcherNoNetworkTests.swift
//  
//
//  Created by Ilian Konchev on 8.12.22.
//

import XCTest
@testable import Fetcher

final class FetcherNoNetworkTests: XCTestCase {
    let fetcher = Fetcher.noNetworkMock

    func testFetching() async throws {
        do {
            _ = try await fetcher.fetch(FetcherAPIURL.create)
            XCTFail("Errors should not be left unhandled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "No internet connection available")
        }
    }

    func testMatchingHTTPCode() async throws {
        do {
            _ = try await fetcher.matchHTTPCode(FetcherAPIURL.create, code: 201)
            XCTFail("Errors should not be left unhandled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "No internet connection available")
        }
    }

    func testFetchingBoth() async throws {
        do {
            typealias DataResponse = (DataResponseMock, DataResponseMock)
            let _: DataResponse = try await fetcher.fetchBoth(FetcherAPIURL.getData, FetcherAPIURL.getData)
            XCTFail("Errors should not be left unhandled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "No internet connection available")
        }
    }

    func testFetchingBoth3() async throws {
        do {
            typealias DataResponse = (DataResponseMock, DataResponseMock, DataResponseMock)
            let _: DataResponse = try await fetcher.fetchBoth(
                FetcherAPIURL.getData,
                FetcherAPIURL.getData,
                FetcherAPIURL.getData
            )
            XCTFail("Errors should not be left unhandled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "No internet connection available")
        }
    }
}
