//
//  Fetcher+Concurrency.swift
//  
//
//  Created by Ilian Konchev on 30.10.21.
//

import Foundation
import os.log

@available(iOS 13.0, macOS 11.0, *)
public extension Fetcher {
    // Execute an `URLRequest` and return the response data
    /// - Parameter request: The `URLRequest` to perform
    /// - Returns: The response's `Data` or ``Fetcher/APIError``
    func perform(_ request: URLRequest) async throws -> Data {
        guard environment.isNetworkingAvailable else {
            throw APIError.noConnectionAvailable
        }
        os_log("^^^ %@", log: .apiData, type: .debug, request.url?.absoluteString ?? "")
        do {
            let (data, response) = try await environment.urlSession.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown
            }

            let url = response.url?.absoluteString ?? "[unknown]"

            guard 200..<300 ~= httpResponse.statusCode else {
                await environment.apiErrorsLogger?.logMessage("Fetcher Response <-- \(httpResponse.statusCode) \(url)")
                switch httpResponse.statusCode {
                case 400:
                    throw tokenError(from: data)
                case 401:
                    throw APIError.unauthorized
                default:
                    try parseError(from: data, response: httpResponse)
                }
                return Data()
            }

            return data
        } catch let error {
            await environment.apiErrorsLogger?.logMessage("Fetcher Error <-- \(error.localizedDescription)")
            if let error = error as? APIError {
                throw error
            } else {
                throw APIError.apiError(reason: error.localizedDescription)
            }
        }
    }

    /// Execute a request to an ``Fetcher/APIURL``
    /// - Returns: A type hinted response or an ``Fetcher/APIError``
    func fetch<T: Decodable>(_ apiURL: APIURL, token: Token?, allowRetry: Bool = true) async throws -> T {
        guard let request = apiURL.request(token: token) else {
            throw APIError.unknownRequest
        }
        do {
            let data = try await perform(request)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .secondsSince1970
            return try decoder.decode(T.self, from: data)
        } catch APIError.unauthorized {
            guard allowRetry else {
                try await environment.logout()
                throw APIError.userLoggedOut
            }
            let newToken = try await environment.refreshToken(token, using: self)
            return try await fetch(apiURL, token: newToken, allowRetry: false)
        } catch APIError.tokenError {
            try await environment.logout()
            throw APIError.userLoggedOut
        } catch let error {
            throw handleError(error)
        }
    }

    /// Execute a request to an ``Fetcher/APIURL`` by attempting to get and refresh the token, if needed
    /// - Returns: A type hinted response or an ``Fetcher/APIError``
    func fetch<T: Decodable>(_ apiURL: APIURL) async throws -> T {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        return try await fetch(apiURL, token: token)
    }

    /// Execute a request to an ``Fetcher/APIURL`` by attemptng to refresh the token first, if needed
    /// - Returns: A boolean representing a successful response or an ``Fetcher/APIError``
    func fetch(_ apiURL: APIURL, allowRetry: Bool = true) async throws -> Bool {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        guard let request = apiURL.request(token: token) else {
            throw APIError.unknownRequest
        }
        do {
            _ = try await perform(request)
            return true
        } catch APIError.unauthorized {
            guard allowRetry else {
                try await environment.logout()
                throw APIError.userLoggedOut
            }
            try await environment.refreshToken(token, using: self)
            return try await fetch(apiURL, allowRetry: false) as Bool
        } catch APIError.tokenError {
            try await environment.logout()
            throw APIError.userLoggedOut
        } catch let error {
            throw handleError(error)
        }
    }

    /// Execute a request to a ``Fetcher/APIURL`` and check if the response headers match a specific HTTP code
    ///
    /// This method attempts to refresh the access token in the environment before calling the API endpoint
    /// - Parameters:
    ///   - apiURL: The APIURL to call
    ///   - code: The expected HTTP response code
    /// - Returns: A boolean representing a matched HTTP response code or an ``Fetcher/APIError``
    func matchHTTPCode(_ apiURL: APIURL, code expectedCode: Int, allowRetry: Bool = true) async throws -> Bool {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        guard let request = apiURL.request(token: token) else {
            throw APIError.unknownRequest
        }

        guard environment.isNetworkingAvailable else {
            throw APIError.noConnectionAvailable
        }

        do {
            let (_, response) = try await environment.urlSession.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown
            }

            guard httpResponse.statusCode == expectedCode else {
                throw APIError.httpError(code: httpResponse.statusCode)
            }

            return true
        } catch APIError.unauthorized {
            guard allowRetry else {
                try await environment.logout()
                throw APIError.userLoggedOut
            }
            try await environment.refreshToken(token, using: self)
            return try await matchHTTPCode(apiURL, code: expectedCode, allowRetry: false)
        } catch APIError.tokenError {
            try await environment.logout()
            throw APIError.userLoggedOut
        } catch let error {
            throw APIError.apiError(reason: error.localizedDescription)
        }
    }

    /// Execute requests to two separate APIURLs and waits for both of them to reply
    ///
    /// This method attempts to refresh the access token in the environment before calling the API endpoint
    /// - Returns: A tuple of the results or an ``Fetcher/APIError``
    func fetchBoth<T1: Decodable, T2: Decodable>(_ apiURL: APIURL, _ apiURL2: APIURL) async throws -> (T1, T2) {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        if token?.isAccessTokenExpired == true {
            let updatedToken = try await environment.refreshToken(token, using: self)

            async let endpoint1: T1 = fetch(apiURL, token: updatedToken)
            async let endpoint2: T2 = fetch(apiURL2, token: updatedToken)

            return try await (endpoint1, endpoint2)
        } else {
            async let endpoint1: T1 = fetch(apiURL, token: token)
            async let endpoint2: T2 = fetch(apiURL2, token: token)

            return try await (endpoint1, endpoint2)
        }
    }

    /// Execute requests to three separate APIURLs and waits for all of them to reply
    ///
    /// This method attempts to refresh the access token in the environment before calling the API endpoint
    /// - Returns: A tuple of the results or an ``Fetcher/APIError``
    // swiftlint:disable large_tuple
    func fetchBoth<T1: Decodable, T2: Decodable, T3: Decodable>(_ apiURL: APIURL, _ apiURL2: APIURL, _ apiURL3: APIURL) async throws -> (T1, T2, T3) {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        if token?.isAccessTokenExpired == true {
            let updatedToken = try await environment.refreshToken(token, using: self)

            async let endpoint1: T1 = fetch(apiURL, token: updatedToken)
            async let endpoint2: T2 = fetch(apiURL2, token: updatedToken)
            async let endpoint3: T3 = fetch(apiURL3, token: updatedToken)

            return try await (endpoint1, endpoint2, endpoint3)
        } else {
            async let endpoint1: T1 = fetch(apiURL, token: token)
            async let endpoint2: T2 = fetch(apiURL2, token: token)
            async let endpoint3: T3 = fetch(apiURL3, token: token)

            return try await (endpoint1, endpoint2, endpoint3)
        }
    }
}
