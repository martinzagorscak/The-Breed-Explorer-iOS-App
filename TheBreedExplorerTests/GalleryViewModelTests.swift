//
//  GalleryViewModelTests.swift
//  TheBreedExplorerTests
//

import Foundation
import Testing
@testable import TheBreedExplorer

@MainActor
struct GalleryViewModelTests {
    private let breed = DogBreed(id: "bulldog/french", name: "Bulldog French")

    private func makeViewModel(
        api: SpyDogAPI = SpyDogAPI(),
        favorites: FavoritesStore = FavoritesStore()
    ) -> GalleryViewModel {
        GalleryViewModel(breed: breed, breedService: BreedService(api: api), favoritesStore: favorites)
    }

    @Test func loadShowsImages() async {
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded(APIDogBreedGalleryResponse.fixture.imageURLs))
    }

    @Test func emptyResponseShowsEmptyState() async {
        let viewModel = makeViewModel(api: SpyDogAPI(images: [.success(.empty)]))

        await viewModel.load()

        #expect(viewModel.state == .empty)
    }

    @Test func loadFailureShowsErrorMessage() async {
        let error = DogAPIError.httpStatus(404)
        let viewModel = makeViewModel(api: SpyDogAPI(images: [.failure(error)]))

        await viewModel.load()

        #expect(viewModel.state == .error(message: error.userMessage))
    }

    @Test func retryAfterErrorShowsImages() async {
        let api = SpyDogAPI(images: [.failure(.httpStatus(500)), .success(.fixture)])
        let viewModel = makeViewModel(api: api)
        await viewModel.load()

        await viewModel.retry()

        #expect(viewModel.state == .loaded(APIDogBreedGalleryResponse.fixture.imageURLs))
    }

    @Test func refreshReplacesImagesWithNewBatch() async throws {
        let newBatch = APIDogBreedGalleryResponse(
            imageURLs: [try #require(URL(string: "https://images.dog.ceo/breeds/bulldog-french/new.jpg"))],
            status: "success"
        )
        let viewModel = makeViewModel(api: SpyDogAPI(images: [.success(.fixture), .success(newBatch)]))
        await viewModel.load()

        await viewModel.refresh()

        #expect(viewModel.state == .loaded(newBatch.imageURLs))
    }

    @Test func failedRefreshKeepsCurrentImages() async {
        let viewModel = makeViewModel(api: SpyDogAPI(images: [.success(.fixture), .failure(.httpStatus(500))]))
        await viewModel.load()

        await viewModel.refresh()

        #expect(viewModel.state == .loaded(APIDogBreedGalleryResponse.fixture.imageURLs))
    }

    @Test func toggleFavoriteIsSharedThroughStore() {
        let favorites = FavoritesStore()
        let viewModel = makeViewModel(favorites: favorites)

        viewModel.toggleFavorite()

        #expect(viewModel.isFavorite)
        #expect(favorites.isFavorite(breed))
    }
}
