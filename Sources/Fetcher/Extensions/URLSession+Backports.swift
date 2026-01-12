//
//  URLSession+Backports.swift
//
//
//  Created by Ilian Konchev on 18.11.21.
//

import Foundation

@available(iOS, deprecated: 15.0, message: "Use the built-in API instead")
extension URLSession {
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
