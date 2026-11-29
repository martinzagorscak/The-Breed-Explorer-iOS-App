//
//  BreedListViewModelTests.swift
//  TheBreedExplorerTests
//

import Foundation
import Testing
@testable import TheBreedExplorer

@MainActor
struct BreedListViewModelTests {
    private func makeViewModel(api: SpyDogAPI = SpyDogAPI()) -> (BreedListViewModel, FavoritesStore) {
        let favorites = FavoritesStore()
        let viewModel = BreedListViewModel(breedService: BreedService(api: api), favoritesStore: favorites)
        return (viewModel, favorites)
    }

    private func names(_ state: LoadState<[BreedListItem]>) -> [String] {
        guard case .loaded(let items) = state else { return [] }
        return items.map(\.name)
    }

    @Test func initialStateIsLoading() {
        let (viewModel, _) = makeViewModel()

        #expect(viewModel.state == .loading)
    }

    @Test func loadShowsAllBreeds() async {
        let (viewModel, _) = makeViewModel()

        await viewModel.load()

        #expect(names(viewModel.state) == APIDogBreedsResponse.fixture.dogBreeds.map(\.name))
    }

    @Test func loadFailureShowsErrorMessage() async {
        let error = DogAPIError.transport(URLError(.notConnectedToInternet))
        let (viewModel, _) = makeViewModel(api: SpyDogAPI(breeds: [.failure(error)]))

        await viewModel.load()

        #expect(viewModel.state == .error(message: error.userMessage))
    }

    @Test func emptyResponseShowsEmptyState() async {
        let empty = APIDogBreedsResponse(breedMap: [:], status: "success")
        let (viewModel, _) = makeViewModel(api: SpyDogAPI(breeds: [.success(empty)]))

        await viewModel.load()

        #expect(viewModel.state == .empty)
        #expect(viewModel.isSearching == false)
    }

    @Test func cancelledRequestIsNotShownAsError() async {
        let (viewModel, _) = makeViewModel(api: SpyDogAPI(breeds: [.failure(.cancelled)]))

        await viewModel.load()

        #expect(viewModel.state == .loading)
    }

    @Test func retryAfterErrorLoadsBreeds() async {
        let api = SpyDogAPI(breeds: [.failure(.httpStatus(500)), .success(.fixture)])
        let (viewModel, _) = makeViewModel(api: api)
        await viewModel.load()

        await viewModel.retry()

        #expect(names(viewModel.state).isEmpty == false)
        #expect(api.fetchAllBreedsCallCount == 2)
    }

    @Test func searchFiltersByCaseInsensitivePrefix() async {
        let (viewModel, _) = makeViewModel()
        await viewModel.load()

        viewModel.searchQuery = "BULL"
        viewModel.applySearchQuery()

        #expect(names(viewModel.state) == ["Bulldog Boston", "Bulldog English", "Bulldog French"])
    }

    @Test func searchMatchesOnlyTheStartOfTheName() async {
        let (viewModel, _) = makeViewModel()
        await viewModel.load()

        viewModel.searchQuery = "french"
        viewModel.applySearchQuery()

        #expect(viewModel.state == .empty)
        #expect(viewModel.isSearching)
    }

    @Test func clearingSearchShowsAllBreedsAgain() async {
        let (viewModel, _) = makeViewModel()
        await viewModel.load()
        viewModel.searchQuery = "pug"
        viewModel.applySearchQuery()

        viewModel.searchQuery = ""
        viewModel.applySearchQuery()

        #expect(names(viewModel.state).count == APIDogBreedsResponse.fixture.dogBreeds.count)
    }

    @Test func searchIsNotAppliedUntilDebounceFires() async {
        let (viewModel, _) = makeViewModel()
        await viewModel.load()

        viewModel.searchQuery = "pug"

        #expect(names(viewModel.state).count == APIDogBreedsResponse.fixture.dogBreeds.count)
    }

    @Test func toggleFavoriteUpdatesItemAndSharedStore() async throws {
        let (viewModel, favorites) = makeViewModel()
        await viewModel.load()
        let pug = try #require(APIDogBreedsResponse.fixture.dogBreeds.first { $0.id == "pug" })

        viewModel.toggleFavorite(pug)

        guard case .loaded(let items) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(items.first { $0.id == "pug" }?.isFavorite == true)
        #expect(items.filter(\.isFavorite).count == 1)
        #expect(favorites.isFavorite(pug))
    }
}
