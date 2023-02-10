//
//  FetcherEnvironmentMock.swift
//  
//
//  Created by Ilian Konchev on 6.12.22.
//

import Foundation
@testable import Fetcher

@MainActor
final class FetcherEnvironmentMock: FetcherEnvironment {
    var urlSession: URLSession
    var isNetworkingAvailable: Bool
    var refreshTokenURL: APIURL? = FetcherAPIURL.refreshToken
    var apiErrorsLogger: FetcherLogger?

    var token: Token? = Token(accessToken: "abc123",
                              expiresIn: Int32(Date().addingTimeInterval(3600).timeIntervalSince1970),
                              refreshToken: "123abc",
                              refreshExpiresIn: Int32(Date().addingTimeInterval(86_400).timeIntervalSince1970),
                              tokenType: "bearer")

    init(isNetworkingAvailable: Bool = true) {
        self.isNetworkingAvailable = isNetworkingAvailable
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [
            URLProtocolMock<FetcherAPIURLMock>.self,
            URLProtocolMock<FailingAPIURLMock>.self
        ]
        urlSession = URLSession(configuration: configuration)
    }

    func updateToken(to newToken: Token?, logger: FetcherLogger?) async throws -> Token? {
        token = newToken
        return token
    }

    func refreshToken(_ token: Token?, using fetcher: Fetcher) async throws -> Token? {
        self.token = Token(accessToken: "abc123",
                      expiresIn: Int32(Date().addingTimeInterval(3600).timeIntervalSince1970),
                      refreshToken: "123abc",
                      refreshExpiresIn: Int32(Date().addingTimeInterval(86_400).timeIntervalSince1970),
                      tokenType: "bearer")
        return self.token
    }

    func getToken(logger: FetcherLogger?) async throws -> Token? {
        token
    }

    func logout() async throws {
        _ = try await updateToken(to: nil, logger: nil)
    }
}
