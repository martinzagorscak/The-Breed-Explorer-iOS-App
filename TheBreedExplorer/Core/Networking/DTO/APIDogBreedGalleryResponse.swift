//
//  APIDogBreedGalleryResponse.swift
//  TheBreedExplorer
//

import Foundation

/// Payload of `GET /breed/{breed}/images/random/{count}`.
nonisolated struct APIDogBreedGalleryResponse: Decodable, Sendable, Equatable {
    let imageURLs: [URL]
    let status: String

    nonisolated enum CodingKeys: String, CodingKey {
        case imageURLs = "message"
        case status
    }
}
