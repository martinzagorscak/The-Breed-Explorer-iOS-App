//
//  BreedListViewModel.swift
//  TheBreedExplorer
//

import Foundation
import Observation

@Observable
final class BreedListViewModel {
    private(set) var state: LoadState<[DogBreed]> = .loading

    private let breedService: BreedService

    init(breedService: BreedService) {
        self.breedService = breedService
    }

    // MARK: - Intents

    /// Called when the screen appears. Uses the cached list if available.
    func load() async {
        await fetch(forceRefresh: false)
    }

    /// "Try again" after an error: shows loading and bypasses the cache.
    func retry() async {
        state = .loading
        await fetch(forceRefresh: true)
    }

    // MARK: - Private

    private func fetch(forceRefresh: Bool) async {
        do throws(DogAPIError) {
            let breeds = try await breedService.breeds(forceRefresh: forceRefresh)
            state = breeds.isEmpty ? .empty : .loaded(breeds)
        } catch .cancelled {
            // Screen went away mid-request: not an error worth showing.
        } catch {
            state = .error(message: error.userMessage)
        }
    }
}
