//
//  APIError.swift
//
//
//  Created by Ilian Konchev on 13.02.20.
//  Copyright © 2020 Ilian Konchev. All rights reserved.
//

import Foundation

/// Represents various errors that can occur during API interactions.
public enum APIError: Error, LocalizedError, Sendable {
    /// An API-specific error with a given reason.
    case apiError(reason: String)
    /// The request was malformed or invalid.
    case badRequest
    /// The input provided was empty.
    case emptyInput
    /// An HTTP error with a specific status code.
    case httpError(code: Int)
    /// No network connection is available.
    case noConnectionAvailable
    /// An error occurred during data parsing.
    case parserError(reason: String)
    /// Protected data is not accessible.
    case protectedDataUnavailable
    /// A server-side error with a given reason.
    case serverError(reason: String)
    /// An error related to token handling, with a reason and an error code.
    case tokenError(reason: String, code: String)
    /// The request was unauthorized.
    case unauthorized
    /// An unknown error occurred.
    case unknown
    /// The received data was in an unknown format.
    case unknownData
    /// The request type was unknown.
    case unknownRequest
    /// The user has been logged out.
    case userLoggedOut

    /// A localized description of the error.
    public var errorDescription: String? {
        switch self {
        case let .apiError(reason):
            return "API error: \(reason)"
        case .badRequest:
            return "Bad request"
        case .emptyInput:
            return "The input should not be empty"
        case let .httpError(code):
            return "HTTP error: \(code)"
        case .noConnectionAvailable:
            return "No internet connection available"
        case let .parserError(reason):
            return "Parser error: \(reason)"
        case .protectedDataUnavailable:
            return "Protected data is not available"
        case let .serverError(reason):
            return reason
        case let .tokenError(reason, code):
            return "Token error: \(reason) [\(code)]"
        case .unauthorized:
            return "Unauthorized action"
        case .unknown:
            return "Unknown error"
        case .unknownData:
            return "Unknown data"
        case .unknownRequest:
            return "Unknown request"
        case .userLoggedOut:
            return "User logged out"
        }
    }
}
