//
//  APIDogBreedsResponse+DogBreeds.swift
//  TheBreedExplorer
//

import Foundation

nonisolated extension APIDogBreedsResponse {
    /// Flattens the breed map into a sorted list of breeds.
    ///
    /// `["bulldog": ["boston", "french"], "pug": []]`
    /// → `Bulldog Boston`, `Bulldog French`, `Pug`
    var dogBreeds: [DogBreed] {
        breedMap
            .flatMap { (breed, subBreeds) -> [DogBreed] in
                if subBreeds.isEmpty {
                    return [DogBreed(id: breed, name: breed.capitalized)]
                }
                return subBreeds.map { subBreed in
                    DogBreed(
                        id: "\(breed)/\(subBreed)",
                        name: "\(breed.capitalized) \(subBreed.capitalized)"
                    )
                }
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
