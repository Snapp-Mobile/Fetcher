//
//  Fetcher.swift
//
//
//  Created by Ilian Konchev on 13.02.20.
//  Copyright © 2020 Ilian Konchev. All rights reserved.
//

import Combine
import Foundation
import os

/// A robust API client responsible for performing network requests, handling responses,
/// and managing authentication tokens.
///
/// `Fetcher` simplifies interaction with RESTful APIs by providing methods for executing
/// `URLRequest` instances, decoding responses into Swift types, and intelligently
/// managing common API concerns such as network availability, HTTP errors,
/// token expiration, and retries. It leverages a `FetcherEnvironment` to
/// abstract away dependencies like `URLSession` and token management logic,
/// making it highly testable and configurable.
public struct Fetcher: Sendable {
    /// The environment in which the `Fetcher` operates.
    ///
    /// This property holds an instance conforming to `FetcherEnvironment`, which provides
    /// essential dependencies such as the `URLSession` for network requests,
    /// a mechanism for logging API errors, and functions for token management
    /// (getting, refreshing, and logging out). This allows the `Fetcher` to be
    /// configured and tested independently of its environment.
    public let environment: FetcherEnvironment

    /// Create an instance of the client
    /// - Parameter environment: the ``Fetcher/FetcherEnvironment`` the client will operate in
    public init(environment: FetcherEnvironment) {
        self.environment = environment
    }

    /// Parses a `ServerErrorResponse` from data and throws the corresponding `APIError`.
    /// - Parameters:
    ///   - data: The `Data` received from the server.
    ///   - httpResponse: The `HTTPURLResponse` received.
    /// - Throws: An `APIError` extracted from the response data, or a generic `httpError` if data is nil.
    func parseError(from data: Data?, response httpResponse: HTTPURLResponse) throws {
        guard let data = data else {
            throw APIError.httpError(code: httpResponse.statusCode)
        }
        let decoder = JSONDecoder()
        do {
            let errorResponse = try decoder.decode(ServerErrorResponse.self, from: data)
            throw errorResponse.apiError
        } catch let error {
            throw handleError(error)
        }
    }

    /// Parses a `TokenErrorResponse` from data and returns the corresponding `APIError`.
    /// - Parameter data: The `Data` received from the server, which might contain a token error.
    /// - Returns: The `APIError` extracted from the response data, or `.badRequest` if data is nil.
    func tokenError(from data: Data?) -> APIError {
        guard let data = data else {
            return APIError.badRequest
        }
        let decoder = JSONDecoder()
        do {
            let errorResponse = try decoder.decode(TokenErrorResponse.self, from: data)
            return errorResponse.apiError
        } catch let error {
            return handleError(error)
        }
    }

    /// Converts a generic `Error` into an `APIError`.
    ///
    /// This function provides detailed parsing for `DecodingError` to generate a descriptive
    /// `.parserError`. It preserves existing `APIError` types and wraps other errors in a generic
    /// `.apiError`.
    /// - Parameter error: The `Error` to be handled.
    /// - Returns: A specific `APIError`.
    func handleError(_ error: Error) -> APIError {
        if let error = error as? DecodingError {
            var errorToReport = error.localizedDescription
            switch error {
            case .dataCorrupted(let context):
                let details =
                    context.underlyingError?.localizedDescription
                    ?? context.codingPath.map(\.stringValue).joined(separator: ".")
                errorToReport = "\(context.debugDescription) - (\(details))"
            case let .keyNotFound(key, context):
                let details =
                    context.underlyingError?.localizedDescription
                    ?? context.codingPath.map(\.stringValue).joined(separator: ".")
                errorToReport = "\(context.debugDescription) - (key: \(key), \(details))"
            case let .typeMismatch(type, context), let .valueNotFound(type, context):
                let details =
                    context.underlyingError?.localizedDescription
                    ?? context.codingPath.map(\.stringValue).joined(separator: ".")
                errorToReport = "\(context.debugDescription) - (type: \(type), \(details))"
            @unknown default:
                return APIError.unknown
            }
            return .parserError(reason: errorToReport)
        } else if let error = error as? APIError {
            return error
        } else {
            return .apiError(reason: error.localizedDescription)
        }
    }
}
