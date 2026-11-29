//
//  BreedListItem.swift
//  TheBreedExplorer
//

import Foundation

/// A breed as shown in the list, combined with its favorite state
/// (Android: `PresentableDogBreed`).
struct BreedListItem: Identifiable, Equatable {
    let breed: DogBreed
    let isFavorite: Bool

    var id: DogBreed.ID { breed.id }
    var name: String { breed.name }
}
