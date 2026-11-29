//
//  GalleryViewModel.swift
//  TheBreedExplorer
//

import Foundation
import Observation
import OSLog

@Observable
final class GalleryViewModel {
    let breed: DogBreed
    private(set) var state: LoadState<[URL]> = .loading

    private let breedService: BreedService
    private let favoritesStore: FavoritesStore

    init(breed: DogBreed, breedService: BreedService, favoritesStore: FavoritesStore) {
        self.breed = breed
        self.breedService = breedService
        self.favoritesStore = favoritesStore
    }

    var isFavorite: Bool {
        favoritesStore.isFavorite(breed)
    }

    deinit {
        // Confirms the view model is released when its screen goes away (M6 memory check).
        Logger.ui.debug("GalleryViewModel deinit")
    }

    // MARK: - Intents

    /// Called when the screen appears. Loads only once per screen.
    func load() async {
        guard case .loading = state else { return }
        await fetch()
    }

    /// "Try again" after an error.
    func retry() async {
        state = .loading
        await fetch()
    }

    /// Pull-to-refresh: fetches a new random batch while the current images stay visible.
    func refresh() async {
        await fetch()
    }

    func toggleFavorite() {
        favoritesStore.toggle(breed)
    }

    // MARK: - Private

    private func fetch() async {
        do throws(DogAPIError) {
            let urls = try await breedService.images(for: breed)
            state = urls.isEmpty ? .empty : .loaded(urls)
        } catch .cancelled {
            // Screen dismissed mid-request.
        } catch {
            // A failed refresh keeps the images already on screen.
            if case .loaded = state { return }
            state = .error(message: error.userMessage)
        }
    }
}
