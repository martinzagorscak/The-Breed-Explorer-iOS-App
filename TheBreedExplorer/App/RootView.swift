//
//  RootView.swift
//  TheBreedExplorer
//

import SwiftUI

/// Hosts the navigation stack and builds each screen from the container
/// (Android: `SetupNavGraph`).
struct RootView: View {
    private let container: AppContainer
    @State private var path: [Route] = []
    @State private var breedListViewModel: BreedListViewModel

    init(container: AppContainer) {
        self.container = container
        _breedListViewModel = State(
            initialValue: container.makeBreedListViewModel()
        )
    }

    var body: some View {
        NavigationStack(path: $path) {
            BreedListView(
                viewModel: breedListViewModel,
                onSelect: { breed in
                    path.append(.gallery(breed))
                }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .gallery(let breed):
                    GalleryView(
                        viewModel: container.makeGalleryViewModel(breed: breed)
                    )
                }
            }
        }
    }
}

#Preview {
    RootView(container: .preview)
}
