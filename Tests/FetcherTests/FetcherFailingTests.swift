//
//  FetcherFailingTests.swift
//  
//
//  Created by Ilian Konchev on 9.12.22.
//

import XCTest
@testable import Fetcher

final class FetcherFailingTests: XCTestCase {
    let fetcher = Fetcher.mock

    func testUnknownURL() async throws {
        do {
            _ = try await fetcher.fetch(FailingAPIURL.unknownRequest)
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Unknown request")
        }
    }

    func testUnknownURLSecondInterface() async throws {
        do {
            let output: String = try await fetcher.fetch(FailingAPIURL.unknownRequest, token: nil)
            XCTFail("\(output) should not be used")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Unknown request")
        }
    }

    func testUnknownURLMatchingHTTPCode() async throws {
        do {
            let output = try await fetcher.matchHTTPCode(FailingAPIURL.unknownRequest, code: 200)
            XCTFail("\(output) should not be used")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Unknown request")
        }
    }

    func testTokenError() async throws {
        do {
            let output = try await fetcher.fetch(FailingAPIURL.tokenError)
            XCTFail("\(output) should not be used")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "User logged out")
        }
    }

    func testTokenErrorSecondInterface() async throws {
        do {
            let output: String = try await fetcher.fetch(FailingAPIURL.tokenError, token: nil)
            XCTFail("\(output) should not be used")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "User logged out")
        }
    }

    func testTokenErrorMatchingHTTPCode() async throws {
        do {
            let output = try await fetcher.matchHTTPCode(FailingAPIURL.tokenError, code: 200)
            XCTFail("\(output) should not be used")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "API error: HTTP error: 400")
        }
    }

}
