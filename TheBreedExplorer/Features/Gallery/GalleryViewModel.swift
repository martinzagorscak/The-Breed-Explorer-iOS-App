//
//  GalleryViewModel.swift
//  TheBreedExplorer
//

import Foundation
import Observation

@Observable
final class GalleryViewModel {
    let breed: DogBreed
    private(set) var state: LoadState<[URL]> = .loading

    private let breedService: BreedService

    init(breed: DogBreed, breedService: BreedService) {
        self.breed = breed
        self.breedService = breedService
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

    // MARK: - Private

    private func fetch() async {
        do throws(DogAPIError) {
            let urls = try await breedService.images(for: breed)
            state = urls.isEmpty ? .empty : .loaded(urls)
        } catch .cancelled {
            // Screen dismissed mid-request.
        } catch {
            state = .error(message: error.userMessage)
        }
    }
}
