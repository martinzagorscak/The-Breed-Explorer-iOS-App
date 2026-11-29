//
//  AppContainer.swift
//  TheBreedExplorer
//

import Foundation

/// Composition root: creates shared dependencies once and builds view models.
final class AppContainer {
    let breedService: BreedService
    let favoritesStore: FavoritesStore

    init(api: any DogAPI = URLSessionDogAPI()) {
        self.breedService = BreedService(api: api)
        self.favoritesStore = FavoritesStore()
    }
}

extension AppContainer {
    /// Container backed by `MockDogAPI`, for SwiftUI previews.
    static let preview = AppContainer(api: MockDogAPI())
}
