//
//  OSLog+Categories.swift
//
//
//  Created by Ilian Konchev on 17.06.20.
//  Copyright © 2020 Ilian Konchev. All rights reserved.
//
import Foundation
import os.log

public extension OSLog {
    private static var subsystem = Bundle.main.bundleIdentifier ?? "Fetcher"

    /// Logs the view cycles like viewDidLoad.
    public static let viewCycle = OSLog(subsystem: subsystem, category: "ViewCycle")
    /// Logs the API data-related info
    public static let apiData = OSLog(subsystem: subsystem, category: "APIData")
    /// Logs generic app info
    public static let app = OSLog(subsystem: subsystem, category: "Application")
    /// Logs out the info that goes to file loggers
    public static let fileLogger = OSLog(subsystem: subsystem, category: "FileLogger")
}
