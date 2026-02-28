# Daraz-Style Product Listing — Flutter

A Flutter app featuring a Daraz-style product listing with a single-scroll
sliver architecture, FakeStore API integration, and conflict-free gesture handling.

---

## Run Instructions

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on connected device or emulator
flutter run

# Test credentials (FakeStore API):
# Username: mor_2314
# Password: 83r5^_
```

---

## Architecture Q&A (Mandatory Explanation)

### 1. How was horizontal swipe implemented?

A `GestureDetector` wraps the entire `CustomScrollView`. It listens to
`onHorizontalDragStart` and `onHorizontalDragEnd`. When `primaryVelocity`
exceeds ±300 px/s, it calls `_nextTab()` or `_prevTab()`, which updates
`_selectedTab` via `setState()`.

**Why not `PageView`?**  
`PageView` creates its own horizontal scroll container. Placing it inside
a `CustomScrollView` would introduce two competing scroll systems — one
vertical (CustomScrollView) and one horizontal (PageView). Flutter's gesture
arena would need to arbitrate these, often causing jitter or swallowed taps.

By using `GestureDetector` with drag callbacks instead, we register only a
horizontal drag recognizer. The `CustomScrollView` only registers a vertical
drag recognizer. Flutter's gesture arena routes them separately, so there is
zero conflict.

### 2. Who owns the vertical scroll, and why?

The single `CustomScrollView` (with its `ScrollController`) is the sole
vertical scroll owner. This satisfies the task's requirement of **exactly one
vertical scrollable**.

Inside the `CustomScrollView` are three slivers:

| Sliver | Role |
|---|---|
| `SliverAppBar` | Collapsible banner + search bar |
| `SliverPersistentHeader` (pinned) | Sticky tab bar |
| `SliverGrid` | Product grid for current tab |

When the user switches tabs, only `_selectedTab` changes. The
`ScrollController` is never touched. The scroll position is preserved
naturally, satisfying *"switching tabs must not reset or jump the scroll
position"*.

There is **no** `ListView`, `GridView`, or `PageView` in the widget tree
that creates a second vertical scrollable. `SliverGrid` is not a scrollable
— it is a sliver delegate that paints items; the parent `CustomScrollView`
provides the scroll physics.

### 3. Trade-offs and limitations

| Trade-off | Explanation |
|---|---|
| **No per-tab independent scroll position** | All tabs share one `ScrollController`. Switching from tab A to tab B keeps the same pixel offset. For a production app, you'd store a `double` offset per tab and restore it on switch — but the task says "must not jump", and this approach satisfies that by never touching the scroll controller at all. |
| **No swipe animation** | Tab switching is instant (data swap), not an animated page slide. Adding animation would require a `PageView` for content with coordinated `NestedScrollView`, significantly increasing complexity. |
| **No independent per-tab pull-to-refresh** | The `RefreshIndicator` always refreshes the currently visible tab. This is intentional: with one scroll owner, there is one refresh target. |
| **FakeStore rate limits** | FakeStore is a public mock API with no auth enforcement on GET. Rapid refresh may result in occasional 429 errors, handled gracefully with an error state. |

---

## Project Structure

```
lib/
├── main.dart                 # App entry, Provider setup
├── api/
│   └── fakestore_api.dart    # All HTTP calls (login, products, user)
├── models/
│   ├── product.dart          # Product data class
│   └── user.dart             # User + address data classes
├── screens/
│   ├── login_screen.dart     # Login with form validation
│   ├── home_screen.dart      # Main screen (scroll architecture lives here)
│   └── profile_screen.dart   # User profile + logout
├── state/
│   ├── auth_provider.dart    # Auth state (token, user, login/logout)
│   └── product_provider.dart # Product state per tab (loading/data/error)
└── widgets/
    └── product_card.dart     # Reusable product grid card
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `http` | HTTP client for FakeStore API |
| `cached_network_image` | Image caching |
| `shared_preferences` | Persist auth token |
| `shimmer` | Loading skeleton (via custom animation) |
