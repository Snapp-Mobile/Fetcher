//
//  FetcherAPIURL.swift
//  
//
//  Created by Ilian Konchev on 6.12.22.
//

import Foundation
@testable import Fetcher

enum FetcherAPIURL: APIURL {
    case create
    case error
    case getData
    case logout
    case refreshToken

    var path: String {
        switch self {
        case .getData:
            return "/getData"
        case .refreshToken:
            return "/token/refresh"
        case .error:
            return "/error"
        case .logout:
            return "/logout"
        default:
            return "/empty"
        }
    }

    var requestMethod: String {
        switch self {
        case .getData, .error:
            return "GET"
        case .refreshToken, .logout, .create:
            return "POST"
        }
    }

    var url: URL? {
        return URL(string: "https://www.example.com")?.appendingPathComponent(path)
    }

    func bodyParams(token: Token?) -> [String : Any]? {
        return nil
    }

    func request(token: Token?) -> URLRequest? {
        guard let url = self.url else { return nil }
        return URLRequest(url: url)
    }

    
}
