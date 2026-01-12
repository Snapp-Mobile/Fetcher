//
//  ErrorHandlingTests.swift
//  
//
//  Created by Ilian Konchev on 8.12.22.
//

import XCTest
@testable import Fetcher

struct InputResponseMock: Codable {
    let input: String
}

struct NumericResponseMock: Codable {
    let data: Int
}

@MainActor
final class ErrorHandlingTests: XCTestCase {
    let fetcher = Fetcher.mock

    
    func testTokenErrorBadRequest() throws {
        let error = fetcher.tokenError(from: nil)
        XCTAssertEqual(error.localizedDescription, "Bad request")
    }

    func testTokenError() throws {
        let tokenError = TokenErrorResponse(code: "001", detail: "Token is expired", message: "Invalid token")
        let data = try XCTUnwrap(JSONEncoder().encode(tokenError))
        let error = fetcher.tokenError(from: data)
        XCTAssertEqual(error.localizedDescription, "Token error: Invalid token\nToken is expired [001]")
    }

    func testTokenErrorBadRequest2() throws {
        let serverError = ServerErrorResponse(message: "File not found")
        let data = try XCTUnwrap(JSONEncoder().encode(serverError))
        let error = fetcher.tokenError(from: data)
        XCTAssertEqual(error.localizedDescription, "Parser error: No value associated with key CodingKeys(stringValue: \"code\", intValue: nil) (\"code\"). - (key: CodingKeys(stringValue: \"code\", intValue: nil), )")
    }

    func testErrorParsing() throws {
        let url = try XCTUnwrap(FetcherAPIURL.getData.url)
        let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: 404, httpVersion: nil, headerFields: nil))
        do {
            try fetcher.parseError(from: nil, response: response)
            XCTFail("Errors should be handled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "HTTP error: 404")
        }
    }

    func testErrorParsingServerResponse() throws {
        let serverError = ServerErrorResponse(message: "File not found")
        let data = try XCTUnwrap(JSONEncoder().encode(serverError))
        let url = try XCTUnwrap(FetcherAPIURL.getData.url)
        let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: 404, httpVersion: nil, headerFields: nil))
        do {
            try fetcher.parseError(from: data, response: response)
            XCTFail("Errors should be handled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "File not found")
        }
    }

    func testAPIErrorProxying() {
        let apiError = APIError.badRequest
        let error = fetcher.handleError(apiError)
        XCTAssertEqual(error.localizedDescription, apiError.localizedDescription)
    }

    func testErrorWrapping() {
        let generalError = NSError(domain: "tests", code: 100, userInfo: [NSLocalizedDescriptionKey: "Some error"])
        let error = fetcher.handleError(generalError)
        XCTAssertEqual(error.localizedDescription, "API error: Some error")
    }

    func testFailingKeyDecoding() async throws {
        do {
            let inputResponse: InputResponseMock = try await fetcher.fetch(FetcherAPIURL.getData)
            XCTFail("Response should no be present: \(inputResponse)")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Parser error: No value associated with key CodingKeys(stringValue: \"input\", intValue: nil) (\"input\"). - (key: CodingKeys(stringValue: \"input\", intValue: nil), )")
        }
    }

    func testFailingTypeDecoding() async throws {
        do {
            let numericResponse: NumericResponseMock = try await fetcher.fetch(FetcherAPIURL.getData)
            XCTFail("Response should no be present: \(numericResponse)")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Parser error: Expected to decode Int but found a string instead. - (type: Int, data)")
        }
    }

    func testDataCorrupted() async throws {
        do {
            let numericResponse: NumericResponseMock = try await fetcher.fetch(FetcherAPIURL.create)
            XCTFail("Response should no be present: \(numericResponse)")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "Parser error: The given data was not valid JSON. - (The data couldn’t be read because it isn’t in the correct format.)")
        }
    }

    func testServerError() async throws {
        do {
            _ = try await fetcher.fetch(FetcherAPIURL.error)
            XCTFail("This should not be hit, error should be handled")
        } catch let error {
            XCTAssertEqual(error.localizedDescription, "This is a server error message")
        }
    }
}
