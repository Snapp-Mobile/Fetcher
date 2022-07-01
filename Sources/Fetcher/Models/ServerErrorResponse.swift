//
//  ServerErrorResponse.swift
//  
//
//  Created by Ilian Konchev on 20.10.21.
//

import Foundation

/// Model that represents a Server API Error
struct ServerErrorResponse: Decodable, Sendable {
    let message: String

    /// the Zeplin API error as a ``Fetcher/APIError``
    var apiError: APIError {
        .serverError(reason: message)
    }
}
