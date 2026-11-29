# The Breed Explorer — iOS Roadmap

Implementation plan for the iOS version of The Breed Explorer, reaching feature parity with the Android app
(`../The-Breed-Explorer-App`). Product requirements are defined in [`specs.md`](specs.md).

Each milestone ends with a buildable, working app and is merged as a separate unit of work.

| # | Milestone | Status |
|---|---|---|
| M0 | Project setup | ✅ |
| M1 | Networking layer | ✅ |
| M2 | Models, services & favorites | ✅ |
| M3 | Breed list | ✅ |
| M4 | Navigation & gallery | ✅ |
| M5 | Search, refresh & favorites | ✅ |
| M6 | Image loading & caching | ✅ |
| M7 | Testing | ✅ |
| M8 | Documentation & release | ✅ |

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
│   └── Favorites/                  FavoritesStore.swift (@Observable)
└── Shared/
    ├── Components/                 LoadingView.swift, FallbackStateView.swift, FavoriteButton.swift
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
| Favorites at breed level | Matches the Android app: a breed can be favorited from its list row and from the gallery toolbar; state is keyed by the stable breed ID. |
| Feature-based folders | Groups everything a screen needs in one place, which is the prevailing convention in SwiftUI projects and scales better than horizontal `Data/Domain/UI` layers. |
| Views named `*View` | SwiftUI convention (`BreedListView`, `GalleryView`). |
| Protocol only at the network boundary | `DogAPI` is a protocol so it can be mocked in tests and previews. Everything above it (`BreedService`, view models) is concrete. No repository or use-case layers unless real logic justifies them. |
| Views consume `DogBreed` directly | Domain models are simple value types, so a separate UI model layer adds no value. A view-specific model is introduced only when formatting or combining data requires it. |
| MVVM with `@Observable` view models | Keeps views declarative and logic testable. A lighter "MV" style (views + observable services, no per-screen VM) is also common in SwiftUI; MVVM is chosen here for testability and clarity. |
| Breeds sorted alphabetically after mapping | Swift `Dictionary` is unordered, unlike the ordered map produced by kotlinx.serialization. |
| Favorites in an `@Observable` store on the main actor | Favorites are UI state read only by views, so main-actor isolation is sufficient. Observation updates every screen that reads the store automatically, replacing the `StateFlow` + `combine` used on Android. No `actor` or `AsyncStream` needed. |
| User-facing text in a String Catalog | All text shown to the user lives in `Localizable.xcstrings` (Android: `strings.xml`). SwiftUI literals are extracted automatically; text built outside views uses `String(localized:comment:)`. Logs and debug output are not localized. |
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

- [x] `DogBreed { id: String, name: String }` — `Identifiable`, `Hashable`, `Sendable`.
- [x] DTO → model mapping (`APIDogBreedsResponse.dogBreeds`): flattens sub-breeds (`"Bulldog French"`),
      capitalizes names, sorts.
- [x] `BreedService`: wraps `DogAPI`, maps DTOs to `DogBreed`, caches the breed list in memory.
- [x] `@Observable FavoritesStore` holding favorite breed IDs, with `toggle(_:)` and `isFavorite(_:)`.
- [x] `AppContainer` (live by default, `.preview` with `MockDogAPI`), created once in `TheBreedExplorerApp`.

**Acceptance:** services have no SwiftUI dependency and are testable with `MockDogAPI`.

---

## M3 — Breed list

- [x] Generic `enum LoadState<Value> { case loading, loaded(Value), empty, error(message:) }`.
- [x] `BreedListViewModel` (`@Observable`) owned via `@State` in `RootView`; loads in `.task`.
- [x] `BreedListView`: scrollable list of breed cards with title "Dog Breeds"; `NavigationStack` lives in `RootView`.
- [x] Loading: `LoadingView`. Empty / error: `FallbackStateView`; error includes a **Try again** action.
- [x] Error handling: `DogAPIError` mapped to a user-facing message; `.cancelled` is ignored (no error state).
- [x] `#Preview` for every state.
- [x] `Localizable.xcstrings` added; all user-facing strings resolved from the catalog.

**Acceptance:** list loads once per launch; rotation does not refetch; all states render correctly.

---

## M4 — Navigation & gallery

- [x] `enum Route: Hashable { case gallery(DogBreed) }`; `NavigationStack(path:)` + `navigationDestination(for:)` in `RootView`.
- [x] `GalleryViewModel` initialized with a `DogBreed`; fetch is cancelled on dismiss.
- [x] Staggered (masonry) grid with adaptive column count, matching Android's `LazyVerticalStaggeredGrid`.
- [x] Reusable `RemoteImage` wrapping `AsyncImage`: paw placeholder while loading, dog fallback on failure,
      fade-in on success (illustrations ported from the Android vector drawables).
- [x] Title "{Breed} gallery"; empty state and error + retry; new strings added to the catalog.

**Acceptance:** core functional requirements from `specs.md` §2 are met; system back button and swipe-back work.

---

## M5 — Search, refresh & favorites

- [x] `.searchable` on the breeds list; case-insensitive prefix match; 300 ms debounce via `.task(id:)`.
- [x] Empty search result: "Try another dog breed keyword"; search field hidden in the error state.
- [x] `.refreshable` on the gallery fetches a new random batch; a failed refresh keeps the current images.
- [x] Favorite toggle (`heart` / `heart.fill`) on each breed row and in the gallery toolbar, backed by
      `FavoritesStore`; state shared across screens.
- [x] `BreedListItem` UI model combines each breed with its favorite state (Android: `PresentableDogBreed`).
- [x] `.sensoryFeedback` on toggle; favorite tint defined in the asset catalog with a dark variant.
- [x] Verify Dark Mode and Dynamic Type (accessibility sizes).

**Acceptance:** all additional features from `specs.md` §5 are implemented.

---

## M6 — Image loading & caching

- [x] `URLCache` sized for image responses (50 MB memory + 200 MB disk), configured at app launch.
- [x] `deinit` logging in view models to confirm they are released.
- [x] Verify with Memory Graph Debugger: no retain cycles; `GalleryViewModel deinit` logged after navigating back.

**Acceptance:** images scrolled off and back on screen (and URLs repeated across random batches) are served from
the cache instead of the network; smooth scrolling on device; no leaks.

---

## M7 — Testing

- [x] `TheBreedExplorerTests` unit test target (Swift Testing), hosted in the app.
- [x] `SpyDogAPI` test double: queued results per call and call counting.
- [x] Mapping and decoding tests (sub-breeds, empty lists, sorting, capitalization, JSON payloads).
- [x] `BreedService` tests (caching, force refresh, error propagation, failed refresh keeps cache).
- [x] View model tests: loading → loaded, error → retry → loaded, empty, cancellation, search filtering, favorites.
- [x] Parameterized tests (`@Test(arguments:)`) for `Endpoint` URL building.
- [ ] Optional: GitHub Actions running `xcodebuild test` on push.

**Acceptance:** mapping, services and view models covered by unit tests; all tests pass.

---

## M8 — Documentation & release

- [x] `README.md`: overview, features, architecture, tech stack, build and test instructions.
- [x] Android vs iOS implementation comparison in the README.
- [x] All acceptance criteria in `specs.md` §7 checked off.
- [ ] Add screenshots to the README.
- [ ] Tag `v1.0.0` once the test suite passes locally.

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
| `*Screen` composable | `*View` struct |
| Coil | `AsyncImage` + `URLCache` |
| Koin | Constructor injection + `AppContainer` |
| `viewModelScope` | `.task` (cancelled with the view) |
| GC, `WeakReference` | ARC, `weak` / `unowned` |
| LeakCanary | Memory Graph Debugger, Instruments |
| JUnit / MockK | Swift Testing / protocol mocks |

## Appendix B — References

- *The Swift Programming Language* — docs.swift.org
- Apple Developer Documentation: SwiftUI, Observation, Swift Concurrency, URLSession, Swift Testing
- WWDC sessions: *Meet async/await in Swift*, *Discover Observation in SwiftUI*, *Migrate your app to Swift 6*,
  *Meet Swift Testing*
