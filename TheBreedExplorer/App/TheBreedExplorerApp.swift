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

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}
