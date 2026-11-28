//
//  Endpoint.swift
//  TheBreedExplorer
//

import Foundation

/// All dog.ceo API endpoints used by the app.
nonisolated enum Endpoint: Sendable, Equatable {
    case allBreeds
    case breedImages(keyword: String, count: Int)

    static let baseURL = URL(string: "https://dog.ceo/api")!

    /// Path relative to `baseURL`. Sub-breed keywords keep their slash
    /// (`bulldog/french` → `breed/bulldog/french/images/random/20`).
    var path: String {
        switch self {
        case .allBreeds:
            "breeds/list/all"
        case let .breedImages(keyword, count):
            "breed/\(keyword)/images/random/\(count)"
        }
    }

    var url: URL {
        Self.baseURL.appending(path: path)
    }
}
