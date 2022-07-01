//
//  APIError.swift
//  
//
//  Created by Ilian Konchev on 13.02.20.
//  Copyright © 2020 Ilian Konchev. All rights reserved.
//

import Foundation

public enum APIError: Error, LocalizedError, Sendable {
    case apiError(reason: String)
    case badRequest
    case emptyInput
    case httpError(code: Int)
    case noConnectionAvailable
    case parserError(reason: String)
    case protectedDataUnavailable
    case serverError(reason: String)
    case tokenError(reason: String, code: String)
    case unauthorized
    case unknown
    case unknownData
    case unknownRequest
    case userLoggedOut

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
