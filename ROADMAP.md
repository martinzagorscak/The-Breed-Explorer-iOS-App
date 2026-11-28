# The Breed Explorer — iOS Roadmap

Implementation plan for the iOS version of The Breed Explorer, reaching feature parity with the Android app
(`../The-Breed-Explorer-App`). Product requirements are defined in [`specs.md`](specs.md).

Each milestone ends with a buildable, working app and is merged as a separate unit of work.

| # | Milestone | Status |
|---|---|---|
| M0 | Project setup | ✅ |
| M1 | Networking layer | ✅ |
| M2 | Models, services & favorites | ☐ |
| M3 | Breed list | ☐ |
| M4 | Navigation & gallery | ☐ |
| M5 | Search, refresh & favorites | ☐ |
| M6 | Modularization (`BreedKit` package) | ☐ |
| M7 | UIKit gallery & interop | ☐ |
| M8 | Performance & image caching | ☐ |
| M9 | Testing & CI | ☐ |
| M10 | C++ core module | ☐ |
| M11 | Documentation & release | ☐ |

---

## Architecture

MVVM with a feature-based structure, following common SwiftUI conventions:

```
TheBreedExplorer/
├── App/
│   ├── TheBreedExplorerApp.swift
│   ├── AppContainer.swift          composition root (dependency wiring)
│   └── RootView.swift              NavigationStack + routes
├── Features/
│   ├── BreedList/
│   │   ├── BreedListView.swift
│   │   └── BreedListViewModel.swift
│   └── Gallery/
│       ├── GalleryView.swift
│       └── GalleryViewModel.swift
├── Core/
│   ├── Networking/                 DogAPI.swift, URLSessionDogAPI.swift, Endpoint.swift, DTOs
│   ├── Models/                     DogBreed.swift
│   ├── Services/                   BreedService.swift (mapping + caching)
│   └── Favorites/                  FavoritesStore.swift
└── Shared/
    ├── Components/                 LoadStateView.swift, FavoriteButton.swift
    └── Extensions/
```

**Dependency flow:** `Features → Core`. Features never depend on each other; navigation between them is
handled in `RootView`. Views talk only to their view model; view models receive services through `init`;
concrete types are wired in `AppContainer`.

### Technical decisions

| Decision | Rationale |
|---|---|
| Breed `id` = API keyword (`"bulldog/french"`) | The Android app derives IDs from list index, which breaks favorites when the list order changes after a refresh. A keyword-based ID is stable. |
| Gallery transitions to `.error` when image fetch fails | The Android gallery stays in loading state indefinitely if the image request fails. |
| Favorites at image level, optionally at breed level | The spec defines favorites on gallery images; the Android app implements them on breeds. iOS supports the spec behavior. |
| Feature-based folders | Groups everything a screen needs in one place, which is the prevailing convention in SwiftUI projects and scales better than horizontal `Data/Domain/UI` layers. |
| Views named `*View` | SwiftUI convention (`BreedListView`, `GalleryView`). |
| Protocol only at the network boundary | `DogAPI` is a protocol so it can be mocked in tests and previews. Everything above it (`BreedService`, view models) is concrete. No repository or use-case layers unless real logic justifies them. |
| Views consume `DogBreed` directly | Domain models are simple value types, so a separate UI model layer adds no value. A view-specific model is introduced only when formatting or combining data requires it. |
| MVVM with `@Observable` view models | Keeps views declarative and logic testable. A lighter "MV" style (views + observable services, no per-screen VM) is also common in SwiftUI; MVVM is chosen here for testability and clarity. |
| Breeds sorted alphabetically after mapping | Swift `Dictionary` is unordered, unlike the ordered map produced by kotlinx.serialization. |
| Favorites held in an `actor` | Thread-safe shared mutable state without manual locking. |
| Swift 6 language mode | Compile-time data-race safety. The project already uses `MainActor` default isolation and approachable concurrency. |

### Project configuration

- Xcode 26, deployment target iOS 26.5.
- `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`: code is main-actor isolated by default; background work is
  explicitly marked `nonisolated` / `@concurrent` or lives in an `actor`.
- `SWIFT_APPROACHABLE_CONCURRENCY = YES`.
- The project uses synchronized folder groups, so any file added under `TheBreedExplorer/` is included in the
  app target automatically. Docs live at the repository root so they are not bundled.

---

## M0 — Project setup

- [x] Add `.gitignore`.
- [x] Create the folder structure above; move `TheBreedExplorerApp.swift` into `App/`, remove template `ContentView.swift`.
- [x] Switch `SWIFT_VERSION` to 6.
- [x] Set up `Logger` (`os`) categories: `network`, `ui`.

**Acceptance:** clean build with zero warnings; folder structure in place.

---

## M1 — Networking layer

- [x] `Endpoint` builds URLs for `allBreeds` and `breedImages(keyword:count:)`; sub-breed keywords
      (`bulldog/french`) produce `/breed/bulldog/french/images/random/20`.
- [x] Codable API models: `APIDogBreedsResponse` (`message` → `breedMap: [String: [String]]`) and
      `APIDogBreedGalleryResponse` (`message` → `imageURLs: [URL]`) via `CodingKeys`.
- [x] `protocol DogAPI: Sendable` with `fetchAllBreeds()` and `fetchImages(keyword:)`, both `async throws(DogAPIError)`.
- [x] `DogAPIError`: `transport(URLError)`, `httpStatus(Int)`, `decoding`, `invalidResponse`, `cancelled`.
- [x] `URLSessionDogAPI` with injected `URLSession`; 5 s request timeout; status code validation.
- [x] `MockDogAPI` with static fixtures for previews and tests.

**Acceptance:** both endpoints return decoded models; errors map to `DogAPIError`; decoding runs off the main actor.

---

## M2 — Models, services & favorites

- [ ] `DogBreed { id: String, name: String }` — `Identifiable`, `Hashable`, `Sendable`.
- [ ] DTO → model mapping (`[DogBreed](response:)` or `extension`): flattens sub-breeds (`"Bulldog French"`),
      capitalizes names, sorts.
- [ ] `BreedService`: wraps `DogAPI`, maps DTOs to `DogBreed`, caches the breed list in memory.
- [ ] `actor FavoritesStore` with `toggle(_:)`, `contains(_:)` and an `AsyncStream` of changes.
- [ ] `AppContainer` with `live` and `preview` configurations.

**Acceptance:** services have no SwiftUI dependency and are testable with `MockDogAPI`.

---

## M3 — Breed list

- [ ] `enum LoadState<Value> { case loading, loaded(Value), empty, failed }`.
- [ ] `BreedListViewModel` (`@Observable`) owned via `@State`; loads in `.task`.
- [ ] `BreedListView`: `List` of breeds with title "Dog Breeds"; `NavigationStack` lives in `RootView`.
- [ ] Loading: `ProgressView`. Empty / error: `ContentUnavailableView`; error includes a **Try again** action.
- [ ] `#Preview` for every state.

**Acceptance:** list loads once per launch; rotation does not refetch; all states render correctly.

---

## M4 — Navigation & gallery

- [ ] `enum Route: Hashable { case gallery(DogBreed) }`; `NavigationStack(path:)` + `navigationDestination(for:)` in `RootView`.
- [ ] `GalleryViewModel` initialized with a `DogBreed`; fetch is cancelled on dismiss.
- [ ] `LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))])` with square, clipped cells.
- [ ] `AsyncImage` phases: placeholder while loading, fallback symbol on failure, fade-in on success.
- [ ] Title "{Breed} gallery"; empty state and error + retry.

**Acceptance:** core functional requirements from `specs.md` §2 are met; system back button and swipe-back work.

---

## M5 — Search, refresh & favorites

- [ ] `.searchable` on the breeds list; case-insensitive prefix match; 300 ms debounce via `.task(id:)`.
- [ ] Empty search result: "Try another dog breed keyword".
- [ ] `.refreshable` on the gallery fetches a new random batch.
- [ ] Favorite toggle (`heart` / `heart.fill`) on gallery images, backed by `InMemoryFavoritesStore`;
      state shared across screens.
- [ ] `.sensoryFeedback` on toggle; favorite tint defined in the asset catalog with a dark variant.
- [ ] Verify Dark Mode and Dynamic Type (accessibility sizes).

**Acceptance:** all additional features from `specs.md` §5 are implemented.

---

## M6 — Modularization (`BreedKit` package)

Extract `Core` into a local Swift package with a minimal, stable public API.

- [ ] Local package `Packages/BreedKit` with targets `BreedKit` (core) and optionally `BreedKitUI`.
- [ ] Public surface limited to `BreedExplorerClient`, `DogBreed`, `BreedKitError`, `BreedKitConfiguration`;
      everything else `internal` / `package`.
- [ ] `BreedKitConfiguration` (base URL, timeout) with defaults, so new options are additive and non-breaking.
- [ ] Public error type does not expose `URLError` / `DecodingError` directly.
- [ ] DocC catalog with a Getting Started article; `///` documentation on all public symbols.
- [ ] API evolution: rename one public method and keep the old one with `@available(*, deprecated, renamed:)`.
- [ ] Optional `BreedKitUI`: drop-in `BreedPickerView`.

**Acceptance:** the app target depends only on the package's public API; DocC builds without warnings.

---

## M7 — UIKit gallery & interop

Alternative gallery implementation in UIKit, embedded in the SwiftUI app.

- [ ] `GalleryViewController` with `UICollectionViewCompositionalLayout` and `UICollectionViewDiffableDataSource`.
- [ ] Cell image loading with cancellation in `prepareForReuse()`.
- [ ] Embedded via `UIViewControllerRepresentable`; switchable through a debug setting.
- [ ] Same states (loading / empty / error) as the SwiftUI gallery.

**Acceptance:** both gallery implementations are functionally equivalent.

---

## M8 — Performance & image caching

- [ ] `actor ImageLoader` with `NSCache` memory cache and de-duplication of concurrent requests per URL.
- [ ] `URLCache` sized for disk caching of image responses.
- [ ] Downsample images to cell size (`CGImageSourceCreateThumbnailAtIndex`).
- [ ] Clear memory cache on memory warning.
- [ ] Verify with Memory Graph Debugger and Instruments (Leaks, Allocations): no retain cycles; view models
      deallocate after navigation back; closures capture `self` weakly where required.

**Acceptance:** no leaks; smooth scrolling on device; measurable memory reduction from downsampling.

---

## M9 — Testing & CI

- [ ] Swift Testing unit tests: mapper (sub-breeds, empty lists, sorting, capitalization).
- [ ] View model tests with `MockDogAPI`: loading → loaded, error → retry → loaded, search filtering.
- [ ] `URLSessionDogAPI` tests using a custom `URLProtocol` stub (no network).
- [ ] Parameterized tests (`@Test(arguments:)`) for `Endpoint` URL building.
- [ ] XCUITest: list → gallery → back.
- [ ] GitHub Actions: `xcodebuild test` on an iOS Simulator for every push and pull request.
- [ ] Optional: `swift-format` / SwiftLint check in CI.

**Acceptance:** CI green; mapping, services and view models covered by unit tests.

---

## M10 — C++ core module

Shared C++ logic consumed from Swift via Swift/C++ interoperability (counterpart to Android NDK/JNI).

- [ ] C++ target `BreedCore` in `BreedKit` exposing `formatBreedName(const std::string& keyword)`
      (`"bulldog/french"` → `"Bulldog French"`).
- [ ] `swiftSettings: [.interoperabilityMode(.Cxx)]` on consuming targets.
- [ ] Breed name formatting in the mapper delegates to `BreedCore`.
- [ ] Document ownership and string conversion boundaries.

**Acceptance:** breed names in the app are produced by the C++ module; covered by tests.

---

## M11 — Documentation & release

- [ ] `README.md`: overview, architecture, tech stack, screenshots, build instructions.
- [ ] Android vs iOS implementation comparison in the README.
- [ ] All acceptance criteria in `specs.md` §7 checked off.
- [ ] Tag `v1.0.0`.

---

## Appendix A — Android → iOS mapping

| Android | iOS |
|---|---|
| `data class` | `struct` (value semantics) |
| `sealed class` | `enum` with associated values |
| `interface` | `protocol` (+ protocol extensions) |
| `?:` / `!!` | `??` / `!`; `if let`, `guard let` |
| `Result<T>` | `throws` / typed `throws(E)` / `Result<T, E>` |
| `remember { mutableStateOf() }` | `@State` |
| `collectAsState()` | Automatic observation of `@Observable` properties |
| `LaunchedEffect` | `.task` / `.task(id:)` |
| `Column` / `Row` / `Box` | `VStack` / `HStack` / `ZStack` |
| `Scaffold` + top bar | `NavigationStack` + `.navigationTitle` / `.toolbar` |
| `popBackStack()` | System back / `@Environment(\.dismiss)` |
| `RecyclerView` + `DiffUtil` | `UICollectionView` + diffable data source |
| `*Screen` composable | `*View` struct |
| `Fragment` lifecycle | `viewDidLoad` / `viewWillAppear` / `viewDidDisappear` / `deinit` |
| `ComposeView` / `AndroidView` | `UIHostingController` / `UIViewControllerRepresentable` |
| GC, `WeakReference` | ARC, `weak` / `unowned` |
| LeakCanary | Memory Graph Debugger, Instruments |
| Gradle module | Swift Package target |
| KDoc / Dokka | `///` + DocC |
| `@Deprecated(replaceWith=)` | `@available(*, deprecated, renamed:)` |
| JUnit / MockK | Swift Testing / protocol mocks |
| JNI / NDK | Swift ↔ C++ interop |

## Appendix B — References

- *The Swift Programming Language* — docs.swift.org
- Apple Developer Documentation: SwiftUI, Observation, Swift Concurrency, URLSession, Swift Testing, DocC
- WWDC sessions: *Meet async/await in Swift*, *Discover Observation in SwiftUI*, *Migrate your app to Swift 6*,
  *Meet Swift Testing*, *Mix Swift and C++*, *Meet DocC documentation in Xcode*
