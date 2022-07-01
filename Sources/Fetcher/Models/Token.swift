//
//  Token.swift
//  
//
//  Created by Ilian Konchev on 31.10.21.
//

import Foundation

/// A model that represents an access token for the Zeplin API
public struct Token: Codable, Sendable {
    /// Access token that allows you to make requests to the API on behalf of a user
    public let accessToken: String
    /// Access token's lifetime in seconds
    public let expiresIn: Int32
    /// Refresh token that allows you to obtain access tokens
    public let refreshToken: String
    /// Refresh token's lifetime in seconds
    public let refreshExpiresIn: Int32
    /// Type of the token returned
    public let tokenType: String

    /// Create a `ZeplinToken` instance
    /// - Parameters:
    ///   - accessToken: Access token that allows you to make requests to the API on behalf of a user
    ///   - expiresIn: Access token's lifetime in seconds
    ///   - refreshToken: Refresh token that allows you to obtain access tokens
    ///   - refreshExpiresIn: Refresh token's lifetime in seconds
    ///   - tokenType: Type of the token returned
    public init(accessToken: String,
                expiresIn: Int32,
                refreshToken: String,
                refreshExpiresIn: Int32,
                tokenType: String) {
        self.accessToken = accessToken
        self.expiresIn = expiresIn
        self.refreshToken = refreshToken
        self.refreshExpiresIn = refreshExpiresIn
        self.tokenType = tokenType
    }

    /// A flag to determine if the access token is expired
    public var isAccessTokenExpired: Bool {
        let now = Date().addingTimeInterval(-180).timeIntervalSince1970
        return TimeInterval(expiresIn) < now
    }

    /// A flag to determine if the refresh token is expired
    public var isRefreshTokenExpired: Bool {
        let now = Date().timeIntervalSince1970
        return TimeInterval(refreshExpiresIn) < now
    }

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case expiresIn = "expires_in"
        case refreshToken = "refresh_token"
        case refreshExpiresIn = "refresh_expires_in"
        case tokenType = "token_type"
    }
}
