//
//  APIURL.swift
//  ZeplinKit
//
//  Created by Ilian Konchev on 24.03.20.
//  Copyright © 2020 Ilian Konchev. All rights reserved.
//

import Foundation

/// A protocol that describes the URL endpoint semantically
public protocol APIURL: Sendable {
    /// Path for the URL
    var path: String { get }
    /// Request method (GET, POST, PATCH, DELETE or HEAD)
    var requestMethod: String { get }
    /// URL from the APIURL
    var url: URL? { get }

    /// Build the parameters for the request body
    /// - Parameter token: a ``Fetcher/Token`` instance (optional)
    /// - Returns: `Dictionary` of parameters for the request body
    func bodyParams(token: Token?) -> [String: Any]?

    /// Build a `URLRequest` for the given APIURL
    /// - Parameter token: a ``Fetcher/Token`` instance (optional)
    /// - Returns: An `URLRequest`
    func request(token: Token?) -> URLRequest?
}
