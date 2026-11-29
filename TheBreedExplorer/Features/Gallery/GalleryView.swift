//
//  GalleryView.swift
//  TheBreedExplorer
//

import SwiftUI

struct GalleryView: View {
    @State private var viewModel: GalleryViewModel
    @State private var columnCount = 2

    init(viewModel: GalleryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("\(viewModel.breed.name) gallery")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    FavoriteButton(isFavorite: viewModel.isFavorite, size: 20) {
                        viewModel.toggleFavorite()
                    }
                }
            }
            .task {
                await viewModel.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
        case .loaded(let urls):
            grid(urls)
        case .empty:
            FallbackStateView(
                title: "We don't own any images of \(viewModel.breed.name) breed.\nIf you own one, share with us on: dog.images@dogs.com"
            )
        case .error(let message):
            FallbackStateView(
                title: "Ruff situation!\n\(message)",
                action: .init(title: "Try again") {
                    Task { await viewModel.retry() }
                }
            )
        }
    }

    /// Staggered (masonry) grid: images keep their aspect ratio, like
    /// Android's `LazyVerticalStaggeredGrid` with adaptive columns.
    private func grid(_ urls: [URL]) -> some View {
        ScrollView {
            HStack(alignment: .top, spacing: 0) {
                ForEach(0..<columnCount, id: \.self) { column in
                    LazyVStack(spacing: 0) {
                        ForEach(Array(stride(from: column, to: urls.count, by: columnCount)), id: \.self) { index in
                            RemoteImage(url: urls[index])
                        }
                    }
                }
            }
        }
        .onGeometryChange(for: Int.self) { proxy in
            max(1, Int(proxy.size.width / 160))
        } action: { newValue in
            columnCount = newValue
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}

// MARK: - Previews

private let previewBreed = DogBreed(id: "bulldog/french", name: "Bulldog French")

#Preview("Loaded") {
    NavigationStack {
        GalleryView(viewModel: AppContainer.preview.makeGalleryViewModel(breed: previewBreed))
    }
}

#Preview("Empty") {
    let api = MockDogAPI(imagesResult: .success(.empty))
    NavigationStack {
        GalleryView(viewModel: AppContainer(api: api).makeGalleryViewModel(breed: previewBreed))
    }
}

#Preview("Error") {
    let api = MockDogAPI(imagesResult: .failure(.transport(URLError(.notConnectedToInternet))))
    NavigationStack {
        GalleryView(viewModel: AppContainer(api: api).makeGalleryViewModel(breed: previewBreed))
    }
}
