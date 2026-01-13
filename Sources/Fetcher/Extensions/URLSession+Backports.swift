//
//  URLSession+Backports.swift
//
//
//  Created by Ilian Konchev on 18.11.21.
//

import Foundation

/// This file provides backported async/await functionality for `URLSession` for older iOS versions.
/// It allows using `async` and `await` with `URLSession`'s data and download tasks
/// on platforms where these APIs are not natively available (pre-iOS 15.0).
///
/// Use the built-in API instead on iOS 15.0 and later.
@available(iOS, deprecated: 15.0, message: "Use the built-in API instead")
extension URLSession {
    /// Performs a URL session data task for the given request asynchronously.
    ///
    /// This is a backported version of `URLSession.data(for:)` using `withCheckedThrowingContinuation`
    /// to provide an `async/await` interface for older iOS/macOS versions.
    ///
    /// - Parameter request: The `URLRequest` to perform.
    /// - Returns: A tuple containing the `Data` and `URLResponse` from the server.
    /// - Throws: An `Error` if the request fails or no data/response is received.
    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await withCheckedThrowingContinuation { continuation in
            let task = self.dataTask(with: request) { data, response, error in
                guard let data = data, let response = response else {
                    let error = error ?? URLError(.badServerResponse)
                    return continuation.resume(throwing: error)
                }

                continuation.resume(returning: (data, response))
            }

            task.resume()
        }
    }

    /// Performs a URL session download task for the given request asynchronously.
    ///
    /// This is a backported version of `URLSession.download(for:)` using `withCheckedThrowingContinuation`
    /// to provide an `async/await` interface for older iOS/macOS versions.
    ///
    /// - Parameter request: The `URLRequest` to perform.
    /// - Returns: A tuple containing the `URL` to the downloaded file and the `URLResponse`.
    /// - Throws: An `Error` if the request fails or no URL/response is received.
    public func download(for request: URLRequest) async throws -> (URL, URLResponse) {
        try await withCheckedThrowingContinuation { completion in
            let task = self.downloadTask(with: request) { url, response, error in
                guard let url = url, let response = response else {
                    let error = error ?? URLError(.badServerResponse)
                    return completion.resume(throwing: error)
                }
                completion.resume(returning: (url, response))
            }
            task.resume()
        }
    }
}
