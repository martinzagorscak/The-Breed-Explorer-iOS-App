//
//  FavoritesStore.swift
//  TheBreedExplorer
//

import Foundation
import Observation

/// In-memory favorite breeds, shared by every screen.
/// `@Observable` makes any view that reads it update automatically on change.
@Observable
final class FavoritesStore {
    private(set) var breedIDs: Set<DogBreed.ID> = []

    func isFavorite(_ breed: DogBreed) -> Bool {
        breedIDs.contains(breed.id)
    }

    func toggle(_ breed: DogBreed) {
        if breedIDs.contains(breed.id) {
            breedIDs.remove(breed.id)
        } else {
            breedIDs.insert(breed.id)
        }
    }
}
