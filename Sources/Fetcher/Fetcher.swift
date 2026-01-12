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

/// API Client
public struct Fetcher: Sendable {
    public let environment: FetcherEnvironment

    /// Create an instance of the client
    /// - Parameter environment: the ``Fetcher/Environment`` the client will operate in
    public init(environment: FetcherEnvironment) {
        self.environment = environment
    }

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
