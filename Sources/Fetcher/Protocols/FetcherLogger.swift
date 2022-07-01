//
//  FetcherLogger.swift
//  
//
//  Created by Ilian Konchev on 30.10.21.
//

import Foundation

/// Protocol that represents a basic logger
public protocol FetcherLogger: Sendable {
    /// Log the given message
    func logMessage(_ message: String) async
}
