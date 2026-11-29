# The Breed Explorer — iOS

A master-detail gallery app for browsing dog breeds and their photos, built with SwiftUI.
It is the iOS counterpart of the Android app [The-Breed-Explorer-App](https://github.com/martinzagorscak/The-Breed-Explorer-App)
and implements the same [product specification](specs.md).

## Features

- **Breed list** — every breed and sub-breed from the [Dog CEO API](https://dog.ceo/dog-api/), sorted by name.
- **Search** — case-insensitive prefix filter with a 300 ms debounce.
- **Gallery** — up to 20 random photos per breed in a staggered (masonry) grid that adapts its column count to the screen width.
- **Favorites** — toggle a breed from its list row or from the gallery toolbar; state is shared across screens (in memory).
- **Pull-to-refresh** on the gallery for a new random batch.
- **Screen states** — loading, empty, and error with retry on both screens.
- **Image loading** — placeholder and failure illustrations, fade-in, and a memory + disk `URLCache`.
- Light / Dark mode, Dynamic Type, VoiceOver labels, and all user-facing text in a String Catalog.

## Architecture

MVVM with a feature-based folder structure:

```
TheBreedExplorer/
├── App/          App entry point, AppContainer (composition root), RootView (navigation), Route
├── Features/
│   ├── BreedList/   BreedListView, BreedListViewModel, BreedListItem
│   └── Gallery/     GalleryView, GalleryViewModel
├── Core/
│   ├── Networking/  DogAPI protocol, URLSessionDogAPI, Endpoint, DTOs, MockDogAPI
│   ├── Models/      DogBreed
│   ├── Services/    BreedService (mapping + in-memory cache)
│   └── Favorites/   FavoritesStore (@Observable)
└── Shared/       LoadState, reusable components, spacing tokens, extensions
TheBreedExplorerTests/   Swift Testing unit tests
```

**Data flow:** `View → ViewModel → BreedService → DogAPI`. Views only talk to their view model. View models
receive their dependencies through `init` and expose a single `LoadState` that the view switches over.
`AppContainer` creates the shared services once and builds a new view model for every screen.

Key decisions (full list in [ROADMAP.md](ROADMAP.md#technical-decisions)):

- **Protocol only at the network boundary.** `DogAPI` is mocked in previews and tests; everything above it is concrete.
- **Observation instead of streams.** `@Observable` view models and `FavoritesStore` replace `StateFlow` + `combine`:
  views re-render when the properties they read change.
- **Stable breed IDs.** A breed's ID is its API keyword (`bulldog/french`), not its list index.
- **Swift 6 language mode** with `MainActor` default isolation; JSON decoding runs off the main actor via `@concurrent`.

## Tech stack

| | |
|---|---|
| Language | Swift 6 |
| UI | SwiftUI |
| State | Observation (`@Observable`) |
| Concurrency | Swift Concurrency (`async/await`, typed throws) |
| Networking | `URLSession` + `Codable` |
| Images | `AsyncImage` + `URLCache` |
| Dependency injection | Constructor injection, `AppContainer` |
| Localization | String Catalog (`Localizable.xcstrings`) |
| Logging | `OSLog` |
| Tests | Swift Testing |
| Minimum iOS | 26.5 |

No third-party dependencies.

## Android vs iOS

| Concern | Android | iOS |
|---|---|---|
| UI | Jetpack Compose | SwiftUI |
| Screen state | `sealed class ViewState` per screen | Generic `LoadState<Value>` enum |
| View model | `ViewModel` + `StateFlow`, `stateIn(viewModelScope)` | `@Observable` class owned via `@State` |
| Combining data | `combine(breeds, favorites, query.debounce())` | Computed `state` property; debounce via `.task(id:)` |
| Loading data | `viewModelScope.launch` in `init` | `.task { await viewModel.load() }`, cancelled with the screen |
| Navigation | Compose Navigation, `@Serializable` routes with `breedId` | `NavigationStack(path:)`, `Hashable` routes carrying the `DogBreed` |
| Networking | Ktor + kotlinx.serialization, `Result<T>` | `URLSession` + `Codable`, `throws(DogAPIError)` |
| Image loading | Coil | `AsyncImage` + `URLCache` |
| DI | Koin modules | `AppContainer` with factory methods |
| Domain layer | Use cases (1:1 repository proxies) | None — view models call `BreedService` directly |
| Favorites | IDs in a `MutableStateFlow` inside the repository | `@Observable FavoritesStore`, shared by both screens |
| UI model | `PresentableDogBreed` | `BreedListItem` |
| Strings | `strings.xml` | `Localizable.xcstrings` |
| Tests | JUnit | Swift Testing |

Improvements over the Android implementation:

- Breed IDs no longer depend on list order, so favorites stay correct after a refresh.
- A failed gallery request shows an error with retry instead of an endless loading state.
- Pull-to-refresh on the gallery.

## Getting started

Requirements: Xcode 26 or later, iOS 26.5 simulator or device.

1. Clone the repository and open `TheBreedExplorer.xcodeproj`.
2. Select the `TheBreedExplorer` scheme and an iOS simulator.
3. Run with **⌘R**.

Every screen and component has SwiftUI previews for each state (loaded, empty, error), backed by `MockDogAPI`.

## Tests

Run with **⌘U** in Xcode, or from the command line:

```sh
xcodebuild test \
  -project TheBreedExplorer.xcodeproj \
  -scheme TheBreedExplorer \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

The suite covers endpoint URL building, DTO decoding and mapping, `BreedService` caching and error handling,
and both view models (loading, empty, error, retry, cancellation, search, favorites, refresh).
