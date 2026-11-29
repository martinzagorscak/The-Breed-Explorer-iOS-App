//
//  BreedListViewModel.swift
//  TheBreedExplorer
//

import Foundation
import Observation
import OSLog

@Observable
final class BreedListViewModel {
    /// Bound to the search field. Filtering uses the debounced `appliedQuery`.
    var searchQuery = ""

    private(set) var appliedQuery = ""
    private var loadState: LoadState<[DogBreed]> = .loading

    private let breedService: BreedService
    private let favoritesStore: FavoritesStore

    init(breedService: BreedService, favoritesStore: FavoritesStore) {
        self.breedService = breedService
        self.favoritesStore = favoritesStore
    }

    /// Screen state: loaded breeds filtered by the applied query and mapped
    /// with their favorite state (Android: `combine(breeds, favorites, query)`).
    var state: LoadState<[BreedListItem]> {
        switch loadState {
        case .loading:
            return .loading
        case .empty:
            return .empty
        case .error(let message):
            return .error(message: message)
        case .loaded(let breeds):
            let items = breeds
                .filter { !isSearching || $0.name.range(of: appliedQuery, options: [.caseInsensitive, .anchored]) != nil }
                .map { BreedListItem(breed: $0, isFavorite: favoritesStore.isFavorite($0)) }
            return items.isEmpty ? .empty : .loaded(items)
        }
    }

    /// `true` when an empty state comes from the search rather than from the API.
    var isSearching: Bool {
        !appliedQuery.isEmpty
    }

    deinit {
        // Confirms the view model is released when its screen goes away (M6 memory check).
        Logger.ui.debug("BreedListViewModel deinit")
    }

    // MARK: - Intents

    /// Called when the screen appears. Uses the cached list if available.
    func load() async {
        await fetch(forceRefresh: false)
    }

    /// "Try again" after an error: shows loading and bypasses the cache.
    func retry() async {
        loadState = .loading
        await fetch(forceRefresh: true)
    }

    /// Called after the search debounce elapses.
    func applySearchQuery() {
        appliedQuery = searchQuery.trimmingCharacters(in: .whitespaces)
    }

    func toggleFavorite(_ breed: DogBreed) {
        favoritesStore.toggle(breed)
    }

    // MARK: - Private

    private func fetch(forceRefresh: Bool) async {
        do throws(DogAPIError) {
            let breeds = try await breedService.breeds(forceRefresh: forceRefresh)
            loadState = breeds.isEmpty ? .empty : .loaded(breeds)
        } catch .cancelled {
            // Screen went away mid-request: not an error worth showing.
        } catch {
            loadState = .error(message: error.userMessage)
        }
    }
}
