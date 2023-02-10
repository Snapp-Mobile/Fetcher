//
//  APIURLMock.swift
//  
//
//  Created by Ilian Konchev on 7.12.22.
//

import Foundation

protocol APIURLMock: CaseIterable, Sendable {
    var apiURL: APIURL { get }
    var responseCode: Int { get }
    var fileName: String? { get }
}
