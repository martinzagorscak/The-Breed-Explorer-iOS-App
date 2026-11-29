//
//  BreedListView.swift
//  TheBreedExplorer
//

import SwiftUI

struct BreedListView: View {
    @Bindable var viewModel: BreedListViewModel
    let onSelect: (DogBreed) -> Void

    var body: some View {
        content
            .navigationTitle("Dog Breeds")
            .toolbarTitleDisplayMode(.inlineLarge)
            .task {
                await viewModel.load()
            }
            .task(id: viewModel.searchQuery) {
                // Debounce: each keystroke cancels the previous task before the sleep ends.
                do {
                    try await Task.sleep(for: .milliseconds(300))
                } catch {
                    return
                }
                viewModel.applySearchQuery()
            }
    }

    /// The search field is shown in every state except the error state (as on Android).
    @ViewBuilder
    private var content: some View {
        if case .error(let message) = viewModel.state {
            FallbackStateView(
                verbatim: message,
                action: .init(title: "Try again") {
                    Task { await viewModel.retry() }
                }
            )
        } else {
            searchableContent
                .searchable(
                    text: $viewModel.searchQuery,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search..."
                )
        }
    }

    @ViewBuilder
    private var searchableContent: some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
        case .loaded(let items):
            breedList(items)
        case .empty where viewModel.isSearching:
            FallbackStateView(title: "Try another dog breed keyword")
        case .empty:
            FallbackStateView(title: "No dog breeds found")
        case .error:
            EmptyView() // Handled in `content`.
        }
    }

    private func breedList(_ items: [BreedListItem]) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.s100) {
                ForEach(items) { item in
                    BreedRow(
                        item: item,
                        onSelect: { onSelect(item.breed) },
                        onToggleFavorite: { viewModel.toggleFavorite(item.breed) }
                    )
                }
            }
            .padding(.horizontal, Spacing.s200)
            .padding(.bottom, Spacing.s200)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

private struct BreedRow: View {
    let item: BreedListItem
    let onSelect: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onSelect) {
                Text(item.name)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.s400)
                    .padding(.vertical, Spacing.s400)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)

            FavoriteButton(isFavorite: item.isFavorite, action: onToggleFavorite)
                .padding(.trailing, Spacing.s200)
        }
        .background(Color(.breedCardBackground), in: .rect(cornerRadius: 16))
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
