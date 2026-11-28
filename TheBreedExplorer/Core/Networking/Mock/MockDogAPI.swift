//
//  MockDogAPI.swift
//  TheBreedExplorer
//

import Foundation

/// In-memory `DogAPI` for SwiftUI previews and unit tests.
nonisolated struct MockDogAPI: DogAPI {
    var breedsResult: Result<APIDogBreedsResponse, DogAPIError> = .success(.fixture)
    var imagesResult: Result<APIDogBreedGalleryResponse, DogAPIError> = .success(.fixture)

    func fetchAllBreeds() async throws(DogAPIError) -> APIDogBreedsResponse {
        try breedsResult.get()
    }

    func fetchImages(keyword: String) async throws(DogAPIError) -> APIDogBreedGalleryResponse {
        try imagesResult.get()
    }
}

// MARK: - Fixtures

nonisolated extension APIDogBreedsResponse {
    static let fixture = APIDogBreedsResponse(
        breedMap: [
            "affenpinscher": [],
            "australian": ["kelpie", "shepherd"],
            "bulldog": ["boston", "english", "french"],
            "dachshund": [],
            "retriever": ["chesapeake", "curly", "flatcoated", "golden"],
            "pug": [],
        ],
        status: "success"
    )
}

nonisolated extension APIDogBreedGalleryResponse {
    static let fixture = APIDogBreedGalleryResponse(
        imageURLs: (1...6).map { URL(string: "https://images.dog.ceo/breeds/bulldog-french/n02108915_\($0).jpg")! },
        status: "success"
    )

    static let empty = APIDogBreedGalleryResponse(imageURLs: [], status: "success")
}
