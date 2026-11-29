//
//  RootView.swift
//  TheBreedExplorer
//

import SwiftUI

/// Hosts the navigation stack and builds each screen from the container.
struct RootView: View {
    @State private var breedListViewModel: BreedListViewModel

    init(container: AppContainer) {
        _breedListViewModel = State(initialValue: container.makeBreedListViewModel())
    }

    var body: some View {
        NavigationStack {
            BreedListView(viewModel: breedListViewModel)
        }
    }
}

#Preview {
    RootView(container: .preview)
}
