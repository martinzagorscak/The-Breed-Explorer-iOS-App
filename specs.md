# The Breed Explorer App — Specs

> Shared product specification for the Android (`../The-Breed-Explorer-App`) and iOS apps.
> Sections 1–6 are platform-agnostic; section 7 defines iOS-specific requirements.

---

## 1. Overview

**The Breed Explorer App** is a master-detail gallery app for browsing dog breeds and their photos.
The UI is fully declarative (Jetpack Compose on Android, SwiftUI on iOS) — no XML layouts or Storyboards.

> **Note on UI:** The focus is on architecture, state management and clean code rather than a
> pixel-perfect design.

## 2. Core Functional Requirements

- **Network Layer:** Fetch the complete list of all dog breeds from the master directory endpoint.
- **Dual-Screen Navigation:**
  - **Screen 1 (Breeds List):** Display the list of dog breeds in a scrollable view. Every breed entry must be
    clickable to open the next screen.
  - **Screen 2 (Gallery Grid):** When a breed is clicked, pass that breed to the second screen and fetch a
    random batch of up to 20 images specifically for that breed. Display these images in a grid layout.
    Include a working back button to return to the list screen.
- **State Management:** Properly handle async data streams and loading states. The UI needs to cleanly show
  loading indicators when fetching data, empty states when there's no content, and a graceful fallback/retry
  option if a network request fails.
- **Image Loading:** Load the network images efficiently, handling placeholders and loading failures properly.

## 3. API Specifications

**Endpoint 1 (Master Breed Directory):**

```
GET https://dog.ceo/api/breeds/list/all
```

**Endpoint 2 (Dynamic Breed Gallery):**

```
GET https://dog.ceo/api/breed/{breed_name}/images/random/20
```

### Example responses

```json
// /breeds/list/all  — "message" maps each breed to its list of sub-breeds
{
  "message": {
    "affenpinscher": [],
    "australian": ["kelpie", "shepherd"],
    "bulldog": ["boston", "english", "french"]
  },
  "status": "success"
}
```

```json
// /breed/{breed_name}/images/random/20  — for a sub-breed: /breed/bulldog/french/images/random/20
{
  "message": [
    "https://images.dog.ceo/breeds/bulldog-french/n02108915_1000.jpg",
    "..."
  ],
  "status": "success"
}
```

## 4. Technical Guidelines

- **Architecture:** Use a standard architectural pattern to cleanly separate your UI layer from your data
  models and business logic.
- **Dependency Injection & Concurrency:** Use standard tools to manage your dependencies and make sure all
  network operations are safely offloaded from the main UI thread.

## 5. Additional Features

- **Favorites UI State:** Allow users to toggle a "Favorite" status on a breed, both from the breeds list
  and from the breed's gallery screen. This state only needs to live in memory during the app's current
  lifecycle.
- **Interactivity:** Add a search bar to filter the breeds list, or add a pull-to-refresh mechanic on the
  gallery grid.

## 6. Quality Goals

| Area | Goal |
|---|---|
| **State Architecture** | Async operations are handled cleanly, data survives screen rotations, and data streams are exposed to the UI in a clear way. |
| **Data Lifecycle** | API payloads are mapped into the app's own models and the network layer is properly isolated. |
| **Code Cleanliness** | Components are decoupled, navigation is well structured, and dependencies are scoped sensibly. |

---

## 7. iOS Platform Requirements

The iOS app implements the same functionality as the Android app, using the native iOS stack.

| Concern | Android | iOS |
|---|---|---|
| UI | Jetpack Compose | SwiftUI (no Storyboards / XIBs / UIKit) |
| Navigation | Compose Navigation, type-safe routes | `NavigationStack` + `navigationDestination(for:)` with `Hashable` routes |
| Presentation state | `ViewModel` + `StateFlow` | `@Observable` view models isolated to `@MainActor` |
| Concurrency | Coroutines, `Dispatchers.IO` | Swift Concurrency (`async/await`, `.task`, typed throws), Swift 6 language mode |
| Data streams | `Flow`, `combine` | Observation: views re-render when the `@Observable` properties they read change |
| Networking | Ktor + kotlinx.serialization | `URLSession` + `Codable` |
| Image loading | Coil | `AsyncImage` with placeholder / failure phases, backed by `URLCache` |
| Dependency injection | Koin | Constructor injection, single composition root (`AppContainer`) |
| List / Grid | `LazyColumn` / `LazyVerticalStaggeredGrid` | `LazyVStack` of cards / masonry grid of `LazyVStack` columns |
| Search / Refresh | Custom search bar | `.searchable` / `.refreshable` |
| Tests | JUnit | Swift Testing |

### Platform specifics

- **Minimum deployment target:** iOS 26.5.
- **State retention:** view models are owned via `@State` by the screen that creates them, so state survives
  view re-evaluation, rotation and window resizing without re-triggering requests.
- **Cancellation:** in-flight requests are cancelled when the owning screen is dismissed.
- **Appearance:** Light / Dark mode and Dynamic Type are supported.

### Acceptance Criteria

- [x] All breeds, including sub-breeds (e.g. "Bulldog French"), are fetched and listed.
- [x] Selecting a breed opens a gallery of up to 20 images in a grid; back navigation (button and swipe) works.
- [x] Both screens handle **loading**, **loaded**, **empty** and **error + retry** states.
- [x] Images show a placeholder while loading and a fallback on failure.
- [x] Networking is isolated behind the `DogAPI` protocol; API payloads (DTOs) are mapped into the app's own models.
- [x] Favorites (in memory), breed search and pull-to-refresh on the gallery are implemented.
- [x] Rotation / resizing does not lose state or trigger duplicate requests.
- [x] Unit tests cover mapping, services and view models.
