//
//  TokenErrorResponse.swift
//  
//
//  Created by Ilian Konchev on 20.10.21.
//

import Foundation

/// Model that represents a Server API Error
struct TokenErrorResponse: Decodable, Sendable {
    let code: String
    let detail: String
    let message: String

    /// the Zeplin API error as a ``Fetcher/APIError``
    var apiError: APIError {
        .tokenError(reason: message + "\n" + detail, code: code)
    }
}
