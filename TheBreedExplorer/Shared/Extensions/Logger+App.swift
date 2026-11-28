//
//  Logger+App.swift
//  TheBreedExplorer
//

import OSLog

extension Logger {
    nonisolated private static let subsystem = Bundle.main.bundleIdentifier ?? "TheBreedExplorer"

    /// Networking: requests, responses, decoding.
    nonisolated static let network = Logger(subsystem: subsystem, category: "network")

    /// UI: view lifecycle, user actions, navigation.
    nonisolated static let ui = Logger(subsystem: subsystem, category: "ui")
}
