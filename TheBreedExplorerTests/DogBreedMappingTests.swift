//
//  DogBreedMappingTests.swift
//  TheBreedExplorerTests
//

import Foundation
import Testing
@testable import TheBreedExplorer

struct DogBreedMappingTests {
    @Test func breedWithoutSubBreedsMapsToSingleBreed() {
        let response = APIDogBreedsResponse(breedMap: ["pug": []], status: "success")

        #expect(response.dogBreeds == [DogBreed(id: "pug", name: "Pug")])
    }

    @Test func subBreedsAreFlattenedWithCombinedNameAndKeyword() {
        let response = APIDogBreedsResponse(breedMap: ["bulldog": ["french", "boston"]], status: "success")

        #expect(response.dogBreeds == [
            DogBreed(id: "bulldog/boston", name: "Bulldog Boston"),
            DogBreed(id: "bulldog/french", name: "Bulldog French"),
        ])
    }

    @Test func breedsAreSortedByName() {
        let response = APIDogBreedsResponse(
            breedMap: ["pug": [], "akita": [], "bulldog": ["french"]],
            status: "success"
        )

        #expect(response.dogBreeds.map(\.name) == ["Akita", "Bulldog French", "Pug"])
    }

    @Test func emptyMapProducesNoBreeds() {
        let response = APIDogBreedsResponse(breedMap: [:], status: "success")

        #expect(response.dogBreeds.isEmpty)
    }

    @Test func decodesBreedListPayload() throws {
        let json = #"{"message":{"bulldog":["french"],"pug":[]},"status":"success"}"#

        let response = try JSONDecoder().decode(APIDogBreedsResponse.self, from: Data(json.utf8))

        #expect(response.breedMap == ["bulldog": ["french"], "pug": []])
        #expect(response.status == "success")
    }

    @Test func decodesGalleryPayload() throws {
        let json = #"{"message":["https://images.dog.ceo/breeds/pug/1.jpg"],"status":"success"}"#

        let response = try JSONDecoder().decode(APIDogBreedGalleryResponse.self, from: Data(json.utf8))

        #expect(response.imageURLs == [URL(string: "https://images.dog.ceo/breeds/pug/1.jpg")!])
    }
}
