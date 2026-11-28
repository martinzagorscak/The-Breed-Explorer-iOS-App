//
//  DogAPI.swift
//  TheBreedExplorer
//

import Foundation

/// Network boundary of the app. The only protocol in the data path,
/// so it can be replaced with `MockDogAPI` in previews and tests.
nonisolated protocol DogAPI: Sendable {
    func fetchAllBreeds() async throws(DogAPIError) -> APIDogBreedsResponse
    func fetchImages(keyword: String) async throws(DogAPIError) -> APIDogBreedGalleryResponse
}

/// Every failure `DogAPI` can produce.
nonisolated enum DogAPIError: Error, Equatable {
    /// No connection, timeout, DNS failure, etc.
    case transport(URLError)
    /// Server responded with a non-2xx status code.
    case httpStatus(Int)
    /// Response body did not match the expected JSON shape.
    case decoding
    /// Response was not an HTTP response.
    case invalidResponse
    /// The request was cancelled (e.g. the screen was dismissed).
    case cancelled
}
