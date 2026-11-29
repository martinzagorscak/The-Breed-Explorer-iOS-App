//
//  TheBreedExplorerApp.swift
//  TheBreedExplorer
//
//  Created by Martin Zagoršćak on 28.11.2026..
//

import SwiftUI

@main
struct TheBreedExplorerApp: App {
    private let container = AppContainer()

    init() {
        Self.configureImageCache()
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }

    /// `AsyncImage` loads through `URLSession.shared`, which uses `URLCache.shared`.
    /// The default cache is small, so images scrolled back into view would be
    /// downloaded again. 50 MB in memory + 200 MB on disk keeps them around.
    private static func configureImageCache() {
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024
        )
    }
}
