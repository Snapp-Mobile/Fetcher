//
//  FetcherEnvironment.swift
//  
//
//  Created by Ilian Konchev on 30.10.21.
//

import Foundation

/// Protocol that describes the Environment that the networking operates in
public protocol FetcherEnvironment: Sendable {
    /// A URL session to use for making the requests
    var urlSession: URLSession { get }
    /// A flag that shows if the networking is abailable
    @MainActor var isNetworkingAvailable: Bool { get }
    /// The API Errors logger, see ``Fetcher/FetcherLogger``
    var apiErrorsLogger: FetcherLogger? { get }
    /// Updates the current token to a new one
    @discardableResult
    func updateToken(to newToken: Token?, logger: FetcherLogger?) async throws -> Token?
    /// attempts to refreshes the token
    @discardableResult
    func refreshToken(_ token: Token?, using fetcher: Fetcher) async throws -> Token?
    /// Return the current token
    func getToken(logger: FetcherLogger?) async throws -> Token?
    /// Logs the user out
    func logout() async throws
}
