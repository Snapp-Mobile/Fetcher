//
//  TokenTests.swift
//  
//
//  Created by Ilian Konchev on 8.12.22.
//

import XCTest
@testable import Fetcher

final class TokenTests: XCTestCase {
    func testTokenExpirationCheck() {
        let token = Token(
            accessToken: "abc123",
            expiresIn: Int32(Date().timeIntervalSince1970),
            refreshToken: "123abc",
            refreshExpiresIn: Int32(Date().timeIntervalSince1970),
            tokenType: "bearer")

        XCTAssertTrue(token.isAccessTokenExpired)
        XCTAssertTrue(token.isRefreshTokenExpired)

        let token2 = Token(
            accessToken: "abc123",
            expiresIn: Int32(Date().addingTimeInterval(3600).timeIntervalSince1970),
            refreshToken: "123abc",
            refreshExpiresIn: Int32(Date().addingTimeInterval(86_400).timeIntervalSince1970),
            tokenType: "bearer")

        XCTAssertFalse(token2.isAccessTokenExpired)
        XCTAssertFalse(token2.isRefreshTokenExpired)
    }
}
