//
//  APIDogBreedsResponse.swift
//  TheBreedExplorer
//

import Foundation

/// Payload of `GET /breeds/list/all`.
///
/// ```json
/// { "message": { "bulldog": ["boston", "french"], "pug": [] }, "status": "success" }
/// ```
nonisolated struct APIDogBreedsResponse: Decodable, Sendable, Equatable {
    /// Breed name → list of sub-breed names (empty if none).
    let breedMap: [String: [String]]
    let status: String
    
    nonisolated enum CodingKeys: String, CodingKey {
        case breedMap = "message"
        case status
    }
}
