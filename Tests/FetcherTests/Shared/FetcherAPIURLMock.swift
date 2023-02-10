//
//  FetcherAPIURLMock.swift
//  
//
//  Created by Ilian Konchev on 6.12.22.
//

import Foundation
@testable import Fetcher

enum FetcherAPIURLMock: String, APIURLMock {
    case create
    case error
    case getData
    case refreshToken
    case logout

    var apiURL: APIURL {
        switch self {
        case .create:
            return FetcherAPIURL.create
        case .error:
            return FetcherAPIURL.error
        case .getData:
            return FetcherAPIURL.getData
        case .logout:
            return FetcherAPIURL.logout
        case .refreshToken:
            return FetcherAPIURL.refreshToken
        }
    }

    var responseCode: Int {
        switch self {
        case .getData:
            return 200
        case .refreshToken, .create:
            return 201
        case .logout:
            return 401
        case .error:
            return 500
        }
    }

    var fileName: String? {
        switch self {
        case .logout, .create:
            return "empty"
        default:
            return rawValue
        }
    }
}
