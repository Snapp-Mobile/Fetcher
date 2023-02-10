//
//  FailingAPIURL.swift
//  
//
//  Created by Ilian Konchev on 9.12.22.
//

import Foundation
@testable import Fetcher

enum FailingAPIURL: APIURL {
    case tokenError
    case unknownRequest

    var path: String {
        switch self {
        case .unknownRequest:
            return "/"
        case .tokenError:
            return "/token"
        }
    }

    var requestMethod: String {
        switch self {
        case .tokenError:
            return "POST"
        case .unknownRequest:
            return "GET"
        }
    }

    var url: URL? {
        return URL(string: "https://www.failure.com")?.appendingPathComponent(path)
    }

    func bodyParams(token: Token?) -> [String : Any]? {
        return nil
    }

    func request(token: Token?) -> URLRequest? {
        guard let url = self.url else { return nil }
        switch self {
        case .unknownRequest:
            return nil
        default:
            return URLRequest(url: url)
        }
    }

}
