//
//  RootView.swift
//  TheBreedExplorer
//

import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var status = "Loading…"

    var body: some View {
        Text(status)
            .multilineTextAlignment(.center)
            .padding()
            .task {
                do {
                    let breeds = try await container.breedService.breeds()
                    let preview = breeds.prefix(5).map(\.name).joined(separator: "\n")
                    status = "\(breeds.count) breeds\n\n\(preview)"
                } catch {
                    status = "Error: \(error)"
                }
            }
    }
}

#Preview("Live API") {
    RootView(container: AppContainer())
}

#Preview("Mock") {
    RootView(container: .preview)
}
