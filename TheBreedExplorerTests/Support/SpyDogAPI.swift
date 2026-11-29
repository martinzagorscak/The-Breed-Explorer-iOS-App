//
//  SpyDogAPI.swift
//  TheBreedExplorerTests
//

import Foundation
import Synchronization
@testable import TheBreedExplorer

/// `DogAPI` test double that returns queued results and counts calls.
/// Each call takes the next queued result; the last one keeps repeating.
final class SpyDogAPI: DogAPI {
    private let breedsResults: Mutex<[Result<APIDogBreedsResponse, DogAPIError>]>
    private let imagesResults: Mutex<[Result<APIDogBreedGalleryResponse, DogAPIError>]>
    private let breedsCalls = Mutex(0)

    init(
        breeds: [Result<APIDogBreedsResponse, DogAPIError>] = [.success(.fixture)],
        images: [Result<APIDogBreedGalleryResponse, DogAPIError>] = [.success(.fixture)]
    ) {
        precondition(!breeds.isEmpty && !images.isEmpty, "Queue at least one result")
        breedsResults = Mutex(breeds)
        imagesResults = Mutex(images)
    }

    var fetchAllBreedsCallCount: Int {
        breedsCalls.withLock { $0 }
    }

    func fetchAllBreeds() async throws(DogAPIError) -> APIDogBreedsResponse {
        breedsCalls.withLock { $0 += 1 }
        let result = breedsResults.withLock { results in
            results.count > 1 ? results.removeFirst() : results[0]
        }
        return try result.get()
    }

    func fetchImages(keyword: String) async throws(DogAPIError) -> APIDogBreedGalleryResponse {
        let result = imagesResults.withLock { results in
            results.count > 1 ? results.removeFirst() : results[0]
        }
        return try result.get()
    }
}
