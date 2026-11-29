//
//  EndpointTests.swift
//  TheBreedExplorerTests
//

import Foundation
import Testing
@testable import TheBreedExplorer

struct EndpointTests {
    @Test(arguments: [
        (Endpoint.allBreeds, "https://dog.ceo/api/breeds/list/all"),
        (Endpoint.breedImages(keyword: "pug", count: 20), "https://dog.ceo/api/breed/pug/images/random/20"),
        (Endpoint.breedImages(keyword: "bulldog/french", count: 20), "https://dog.ceo/api/breed/bulldog/french/images/random/20"),
    ])
    func buildsURL(endpoint: Endpoint, expected: String) {
        #expect(endpoint.url.absoluteString == expected)
    }
}
