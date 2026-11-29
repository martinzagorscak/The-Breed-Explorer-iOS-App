//
//  BreedServiceTests.swift
//  TheBreedExplorerTests
//

import Foundation
import Testing
@testable import TheBreedExplorer

@MainActor
struct BreedServiceTests {
    @Test func secondCallIsServedFromCache() async throws {
        let api = SpyDogAPI()
        let service = BreedService(api: api)

        let first = try await service.breeds()
        let second = try await service.breeds()

        #expect(first == second)
        #expect(api.fetchAllBreedsCallCount == 1)
    }

    @Test func forceRefreshBypassesCache() async throws {
        let api = SpyDogAPI()
        let service = BreedService(api: api)

        _ = try await service.breeds()
        _ = try await service.breeds(forceRefresh: true)

        #expect(api.fetchAllBreedsCallCount == 2)
    }

    @Test func errorIsPropagated() async {
        let service = BreedService(api: SpyDogAPI(breeds: [.failure(.httpStatus(500))]))

        await #expect(throws: DogAPIError.httpStatus(500)) {
            try await service.breeds()
        }
    }

    @Test func failedRefreshKeepsCachedBreeds() async throws {
        let api = SpyDogAPI(breeds: [.success(.fixture), .failure(.httpStatus(500))])
        let service = BreedService(api: api)
        let cached = try await service.breeds()

        await #expect(throws: DogAPIError.httpStatus(500)) {
            try await service.breeds(forceRefresh: true)
        }
        #expect(try await service.breeds() == cached)
    }

    @Test func imagesAreFetchedForBreedKeyword() async throws {
        let service = BreedService(api: SpyDogAPI())

        let urls = try await service.images(for: DogBreed(id: "bulldog/french", name: "Bulldog French"))

        #expect(urls == APIDogBreedGalleryResponse.fixture.imageURLs)
    }
}
