//
//  FetcherMocks.swift
//  
//
//  Created by Ilian Konchev on 6.12.22.
//

import Foundation
@testable import Fetcher

@MainActor
extension Fetcher {
    static let mock = Fetcher(environment: FetcherEnvironmentMock())
    static let noNetworkMock = Fetcher(environment: FetcherEnvironmentMock(isNetworkingAvailable: false))
}
