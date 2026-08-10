//
//  Fetcher+Concurrency.swift
//
//
//  Created by Ilian Konchev on 30.10.21.
//

import Foundation
import os.log

@available(iOS 13.0, macOS 11.0, *)
extension Fetcher {
    /// Executes an `URLRequest` and returns the response data.
    ///
    /// This method performs the given `URLRequest` asynchronously. It first checks for network availability.
    /// If the request is successful and returns a 2xx status code, the response data is returned.
    /// Otherwise, it attempts to parse an error from the response and throws an appropriate `APIError`.
    ///
    /// - Parameter request: The `URLRequest` to perform.
    /// - Returns: The response's `Data`.
    /// - Throws: An `APIError` if the request fails, if there is no network connection, or if the response code is not in the 200-299 range.
    public func perform(_ request: URLRequest) async throws -> Data {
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
            throw handleError(error)
        }
    }

    /// Executes a request for a decodable object from an ``APIURL``.
    ///
    /// This method creates and performs a request for the given ``APIURL``. If the request fails with an
    /// `unauthorized` error and `allowRetry` is `true`, it will attempt to refresh the token and
    /// retry the request once.
    ///
    /// - Parameters:
    ///   - apiURL: The ``APIURL`` endpoint to fetch from.
    ///   - token: An optional `Token` to use for authorization.
    ///   - allowRetry: A boolean indicating whether to retry the request after a token refresh.
    /// - Returns: A decoded object of type `T`.
    /// - Throws: An `APIError` if the request fails, including `userLoggedOut` if token refresh fails or is not allowed.
    public func fetch<T: Decodable>(_ apiURL: APIURL, token: Token?, allowRetry: Bool = true) async throws -> T {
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

    /// Executes a request for a decodable object, automatically handling token retrieval.
    ///
    /// This method retrieves a token from the environment and then calls the fetch method to execute the request.
    /// It simplifies the process of making an authenticated request by managing the token internally.
    ///
    /// - Parameter apiURL: The ``APIURL`` endpoint to fetch from.
    /// - Returns: A decoded object of type `T`.
    /// - Throws: An `APIError` if token retrieval or the request fails.
    public func fetch<T: Decodable>(_ apiURL: APIURL) async throws -> T {
        let token = try await environment.getToken(logger: environment.apiErrorsLogger)
        return try await fetch(apiURL, token: token)
    }

    /// Executes a request to an ``APIURL`` and returns whether the request was successful.
    ///
    /// This method is useful for endpoints where the response body is not important, but the success of the call (indicated by a 2xx HTTP status) is.
    /// It handles token retrieval and optional request retry on authorization failure.
    ///
    /// - Parameters:
    ///   - apiURL: The ``APIURL`` endpoint to call.
    ///   - allowRetry: A boolean indicating whether to retry the request after a token refresh.
    /// - Returns: `true` if the request was successful, otherwise throws an error.
    /// - Throws: An `APIError` if the request fails, including `userLoggedOut` if token refresh fails or is not allowed.
    public func fetch(_ apiURL: APIURL, allowRetry: Bool = true) async throws -> Bool {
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

    /// Executes a request and checks if the response's HTTP status code matches an expected value.
    ///
    /// This method automatically handles token retrieval and can retry the request if an authorization failure occurs.
    /// It is useful for verifying API call outcomes that are communicated solely through HTTP status codes, such as a `204 No Content`.
    ///
    /// - Parameters:
    ///   - apiURL: The ``APIURL`` to call.
    ///   - expectedCode: The expected HTTP response code.
    ///   - allowRetry: A boolean indicating whether to retry the request after a token refresh.
    /// - Returns: `true` if the HTTP response code matches `expectedCode`.
    /// - Throws: An `APIError` if the network request fails, if the status code does not match, or if token refresh fails.
    public func matchHTTPCode(_ apiURL: APIURL, code expectedCode: Int, allowRetry: Bool = true) async throws -> Bool {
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

    /// Executes two API requests concurrently and returns a tuple of their results.
    ///
    /// This method automatically handles token retrieval and refresh. If the token is expired, it refreshes it
    /// before initiating the concurrent requests. Both requests are performed in parallel.
    ///
    /// - Parameters:
    ///   - apiURL: The first ``APIURL`` to fetch from.
    ///   - apiURL2: The second ``APIURL`` to fetch from.
    /// - Returns: A tuple `(T1, T2)` containing the decoded results of the two requests.
    /// - Throws: An `APIError` if token handling or any of the requests fail.
    public func fetchBoth<T1: Decodable, T2: Decodable>(_ apiURL: APIURL, _ apiURL2: APIURL) async throws -> (T1, T2) {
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

    /// Executes three API requests concurrently and returns a tuple of their results.
    ///
    /// This method automatically handles token retrieval and refresh. If the token is expired, it refreshes it
    /// before initiating the concurrent requests. All three requests are performed in parallel.
    ///
    /// - Parameters:
    ///   - apiURL: The first ``APIURL`` to fetch from.
    ///   - apiURL2: The second ``APIURL`` to fetch from.
    ///   - apiURL3: The third ``APIURL`` to fetch from.
    /// - Returns: A tuple `(T1, T2, T3)` containing the decoded results of the three requests.
    /// - Throws: An `APIError` if token handling or any of the requests fail.
    public func fetchBoth<T1: Decodable, T2: Decodable, T3: Decodable>(
        _ apiURL: APIURL,
        _ apiURL2: APIURL,
        _ apiURL3: APIURL
    ) async throws -> (T1, T2, T3) {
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
