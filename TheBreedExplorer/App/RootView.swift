//
//  RootView.swift
//  TheBreedExplorer
//

import SwiftUI

// TEMPORARY (M1): smoke test for the networking layer. Replaced in M3.
struct RootView: View {
    private let api: any DogAPI
    @State private var status = "Loading…"

    init(api: any DogAPI = URLSessionDogAPI()) {
        self.api = api
    }

    var body: some View {
        Text(status)
            .multilineTextAlignment(.center)
            .padding()
            .task {
                do {
                    let breeds = try await api.fetchAllBreeds()
                    let images = try await api.fetchImages(keyword: "bulldog/french")
                    status = "\(breeds.breedMap.count) breeds\n\(images.imageURLs.count) French Bulldog images"
                } catch {
                    status = "Error: \(error)"
                }
            }
    }
}

#Preview("Live API") {
    RootView()
}

#Preview("Mock") {
    RootView(api: MockDogAPI())
}

#Preview("Mock error") {
    RootView(api: MockDogAPI(breedsResult: .failure(.httpStatus(500))))
}
