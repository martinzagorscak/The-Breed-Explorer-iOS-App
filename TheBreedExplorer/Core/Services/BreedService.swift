//
//  BreedService.swift
//  TheBreedExplorer
//

import Foundation

/// Fetches breeds and images, maps API payloads into app models
/// and keeps the breed list in memory for the lifetime of the app.
final class BreedService {
    private let api: any DogAPI
    private var cachedBreeds: [DogBreed]?

    init(api: any DogAPI) {
        self.api = api
    }

    /// Returns the cached list if available, otherwise fetches it.
    /// Pass `forceRefresh: true` to bypass the cache (e.g. "Try again").
    func breeds(forceRefresh: Bool = false) async throws(DogAPIError) -> [DogBreed] {
        if !forceRefresh, let cachedBreeds {
            return cachedBreeds
        }
        let breeds = try await api.fetchAllBreeds().dogBreeds
        cachedBreeds = breeds
        return breeds
    }

    /// A new random batch of images on every call (not cached).
    func images(for breed: DogBreed) async throws(DogAPIError) -> [URL] {
        try await api.fetchImages(keyword: breed.id).imageURLs
    }
}
