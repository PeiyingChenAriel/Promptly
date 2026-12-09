//
//  Logging.swift
//  Promptly
//

import OSLog

/// App-wide loggers. Use these instead of `print()` so messages show up
/// filtered by category in the Xcode console and Console.app.
extension Logger {
    nonisolated private static let subsystem = Bundle.main.bundleIdentifier ?? "Promptly"

    nonisolated static let app = Logger(subsystem: subsystem, category: "App")
    nonisolated static let network = Logger(subsystem: subsystem, category: "Network")
}
