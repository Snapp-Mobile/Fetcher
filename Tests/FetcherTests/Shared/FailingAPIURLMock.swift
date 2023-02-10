//
//  FailingAPIURLMock.swift
//  
//
//  Created by Ilian Konchev on 9.12.22.
//

import Foundation
@testable import Fetcher

enum FailingAPIURLMock: String, APIURLMock {
    case tokenError
    case unknownRequest

    var apiURL: APIURL {
        switch self {
        case .tokenError:
            return FailingAPIURL.tokenError
        case .unknownRequest:
            return FailingAPIURL.unknownRequest
        }
    }

    var responseCode: Int {
        switch self {
        case .unknownRequest:
            return 200
        case .tokenError:
            return 400
        }
    }

    var fileName: String? {
        switch self {
        case .unknownRequest:
            return "empty"
        default:
            return rawValue
        }
    }
}
