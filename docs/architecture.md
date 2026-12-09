# Architecture

## Goals

1. Keep the notice feature easy to change: swap the mock API for a real one
   without touching widgets.
2. Make every read-state change optimistic and reversible.
3. Keep the UI honest: one source of truth for the unread count, no hidden
   retries, no silent data loss.
4. Leave the seams visible in tests.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│ presentation                                                 │
│  NoticesScreen (scaffold + layout)                           │
│  NoticeBoardActions (tap / mark-all / refresh / retry)      │
│  NoticeBoardContent, cards, badges, states, skeleton         │
│  NoticesController (AsyncNotifier) + derived providers       │
└───────────────────────────────┬──────────────────────────────┘
                                │ calls use cases, reads Result
┌───────────────────────────────▼──────────────────────────────┐
│ domain                                                       │
│  Notice, NoticeCategory                                      │
│  NoticeRepository (contract)                                 │
│  GetNotices, MarkNoticeAsRead, MarkAllNoticesAsRead          │
│  Result<T> = Success<T> | Failure(AppFailure)                │
└───────────────────────────────▲──────────────────────────────┘
                                │ implements
┌───────────────────────────────┴──────────────────────────────┐
│ data                                                         │
│  DioNoticeRemoteDataSource  ◄── Dio ◄── MockApiAdapter        │
│  SharedPreferencesNoticeLocalDataSource  ◄── LocalStorage     │
│  NoticeModel (Freezed + json_serializable)                   │
│  NoticeRepositoryImpl (merge, persist, map errors)           │
└──────────────────────────────────────────────────────────────┘
```

`presentation` imports `domain` only. `data` imports `domain` only. Flutter
imports live in `presentation`, `core` and `shared`, never in `domain`.

## Composition root

`main.dart` is the startup sequence:

1. bind Flutter, initialize localization (easy_localization metadata + Bangla
   date symbols);
2. `AppInitializer.initialize()` loads `SharedPreferences`, reads the bundled
   notice seed, creates `DebugFailureFlags` (restored from storage, so an
   armed failure survives a restart for manual state review), builds
   `MockApiServer`, wraps it in `MockApiAdapter`, creates the Dio client,
   and constructs the repository;
3. `runApp` overrides `localStorageServiceProvider` and
   `appDependenciesProvider` with those instances.

`AppDependencies` is intentionally tiny: the debug flags and the repository.
Use-case providers derive from it. Tests override `getNoticesProvider`,
`markNoticeAsReadProvider`, `markAllNoticesAsReadProvider` and
`localStorageServiceProvider`; the rest of the graph runs unmodified.

Riverpod 3 retries failing providers by default. `ProviderScope(retry: ...)`
returns `null` so a failed load stays failed until the student presses Retry.
Otherwise a broken request would look like an endless skeleton.

## Read-state model

Three facts must agree: the server, the device, and the pixels.

- **Server**: `POST /notices/{id}/read`, `POST /notices/read-all`.
- **Device**: `LocalStorageService` stores `Map<String, bool>` as JSON under
  one key, plus theme and locale.
- **Pixels**: `NoticesState.notices` inside the controller.

On load:

1. fetch notices from Dio;
2. read the local snapshot;
3. overlay local flags on top of the API's `is_read` (local wins);
4. persist the merged snapshot;
5. filter to unread if requested.

Persisting the merged snapshot on every load is what makes "mark all read"
correct: it covers every notice the app has seen, not only the ones in the
current filter.

`NoticeRepositoryImpl` treats a local write failure **after** a successful
server write as non-fatal and logs it. The server is the authority; rolling the
optimistic UI back at that point would make the app disagree with the backend.
A local write failure **before** any server call (e.g. during load) is also
non-fatal for the list itself.

## Optimistic updates

Single notice (`NoticesController.markAsRead`):

```
state: notice.isRead = true, pendingNoticeIds += id
  └─ await use case
       ├─ success → pendingNoticeIds -= id
       └─ failure → replace only that notice with the previous instance,
                    pendingNoticeIds -= id, return AppFailure
```

Only the affected notice is replaced on rollback, so a concurrent change to a
different card survives. The guard `previousNotice.isRead` and the pending set
make a second tap a no-op; `isMarkingAll` blocks single updates, and a non-empty
pending set blocks mark-all.

Mark all (`NoticesController.markAllAsRead`):

```
previousNotices = state.notices
state: every notice read, isMarkingAll = true
  └─ await use case
       ├─ success → isMarkingAll = false
       └─ failure → restore previousNotices, isMarkingAll = false
```

Refresh is skipped while a save is in flight. When a refresh does run, notices
with a still-pending id are re-marked read in the new snapshot so a slow server
response cannot visually undo a request that is still in flight.

## Presentation composition

- `NoticesScreen` owns only the `AppScaffold` plus the board layout: header,
  filter chips and the content area.
- `NoticeBoardActions` owns the user-action handlers (snackbars, retries, tap
  orchestration) so no behaviour lives in the screen; the screen passes its
  callbacks straight to the header and content widgets.
- `NoticeBoardContent` is a pure renderer for `AsyncValue<NoticesState>`:
  skeleton, error, empty, or list. The same widget is tested directly through
  the screen.
- `NoticeFilterController` and `ExpandedNoticeController` are separate
  keep-alive notifiers; changing a filter never refetches or mutates notices.
- `visibleNotices` keeps an expanded notice visible in the Unread filter even
  after it becomes read, so opening a card does not rip it off the screen.
  Collapsing it or switching filters removes it.
- `unreadNoticeCountProvider` watches the same state, so the header badge and
  the Unread chip can never disagree.

## Errors

- Data sources throw `AppException` (network, timeout, server, parsing,
  storage) with `statusCode`, `cause`, `stackTrace`.
- `ErrorMapper` converts `DioException` and unknown errors to `AppException`.
- `NoticeRepositoryImpl` converts to `AppFailure` at the domain boundary.
- Use cases catch `AppFailure` and return `Failure`; unexpected errors become
  `AppFailure.unexpected` with a debug message.
- `AppFailure.messageKey` points at a translation key; the UI never renders a
  raw exception string.
- The controller stores `AppFailure` as the `AsyncError` error, which the error
  widget localizes.

## Storage

`LocalStorageService` decodes once at startup and caches read states in memory.
Corrupt JSON, unknown theme values and unsupported locale codes are discarded
and logged, never fatal. Writes are awaited so callers can surface failures, but
the repository downgrades post-server write failures to warnings.

## Localization

`easy_localization` provides delegates and translations. Riverpod's
`LocaleController` is the source of truth for the selected locale and the value
persisted to disk; `_AppView` listens and calls `context.setLocale`, with
`saveLocale: false` so storage stays in one place. `startLocale` is read from
storage before the first frame.

## Theme

`AppPalette` is a `ThemeExtension` holding semantic tokens (surfaces, text
levels, borders, primary soft, success, error soft, unread surface, skeleton,
shadow) for light and dark. Widgets read `context.palette`, never hard-coded
colors. Spacing, radii and text styles are separate token classes. Category
tones use a dedicated `CategoryColors` map that resolves per brightness.

## Testing strategy

- **Repository**: mocktail mocks for both data sources. Covers merge precedence,
  snapshot persistence, unread filtering, typed failures, and local-write
  failures on both sides of a server call.
- **Controller**: `ProviderContainer.test()` with hand-written fakes whose
  futures can be completed manually. Covers optimistic state, rollback, guards,
  refresh, retry and derived providers. Auto-retry is disabled in the container.
- **Widgets**: real `ProviderScope` + `EasyLocalization` + `MaterialApp`, with
  translations preloaded once and injected through a small `AssetLoader` so each
  test does not depend on the asset bundle's async behaviour.
- **Storage**: `SharedPreferences.setMockInitialValues`, including corrupted
  payload recovery.

## Trade-offs

- A single `NoticesState` object instead of separate list/count providers keeps
  pending flags, counts and notices atomically consistent.
- `keepAlive` controllers and providers avoid re-fetching when the screen
  rebuilds; the app has one screen and one long-lived board.
- The mock server is not a test double for the repository; tests use fakes at
  the use-case boundary, which keeps them fast and deterministic.
- Generated code is committed so a clone can run without build_runner.
