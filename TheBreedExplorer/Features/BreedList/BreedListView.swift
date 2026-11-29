//
//  BreedListView.swift
//  TheBreedExplorer
//

import SwiftUI

struct BreedListView: View {
    let viewModel: BreedListViewModel
    let onSelect: (DogBreed) -> Void

    var body: some View {
        content
            .navigationTitle("Dog Breeds")
            .toolbarTitleDisplayMode(.inlineLarge)
            .task {
                await viewModel.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
        case .loaded(let breeds):
            breedList(breeds)
        case .empty:
            FallbackStateView(title: "No dog breeds found")
        case .error(let message):
            FallbackStateView(
                verbatim: message,
                action: .init(title: "Try again") {
                    Task { await viewModel.retry() }
                }
            )
        }
    }

    private func breedList(_ breeds: [DogBreed]) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.s100) {
                ForEach(breeds) { breed in
                    BreedRow(breed: breed) {
                        onSelect(breed)
                    }
                }
            }
            .padding(.horizontal, Spacing.s200)
            .padding(.bottom, Spacing.s200)
        }
    }
}

private struct BreedRow: View {
    let breed: DogBreed
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            Text(breed.name)
                .font(.body)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.s400)
                .padding(.vertical, Spacing.s400)
                .background(Color(.breedCardBackground), in: .rect(cornerRadius: 16))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Previews

#Preview("Loaded") {
    NavigationStack {
        BreedListView(viewModel: AppContainer.preview.makeBreedListViewModel()) { _ in }
    }
}

#Preview("Empty") {
    let api = MockDogAPI(breedsResult: .success(APIDogBreedsResponse(breedMap: [:], status: "success")))
    NavigationStack {
        BreedListView(viewModel: AppContainer(api: api).makeBreedListViewModel()) { _ in }
    }
}

#Preview("Error") {
    let api = MockDogAPI(breedsResult: .failure(.transport(URLError(.notConnectedToInternet))))
    NavigationStack {
        BreedListView(viewModel: AppContainer(api: api).makeBreedListViewModel()) { _ in }
    }
}

#Preview("Loading") {
    LoadingView()
}
