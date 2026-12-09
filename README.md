# Notice 101

A student notice board built with Flutter: browse announcements, open them, and
mark one or all as read with optimistic updates that roll back if the API
rejects the change.

The app ships with a **mock API** so it runs offline with no backend, but the
boundaries are real: Dio + a custom `HttpClientAdapter`, repository interfaces,
use cases, and a presentation layer that never imports `data/`.

## Contents

- [Screenshots](#screenshots)
- [Features](#features)
- [Architecture](#architecture)
- [Getting started](#getting-started)
- [Mock API](#mock-api)
- [Debug states](#debug-states)
- [Localization and theme](#localization-and-theme)
- [Tests](#tests)
- [Deliberate deviations](#deliberate-deviations)

## Screenshots

Screenshots live in `docs/screenshots/`. They are captured manually from a
running build (see `docs/screenshots/README.md` for the exact steps); the
directory is created but contains no images yet.

Planned set:

| File | State |
| --- | --- |
| `01-all-light.png` | All filter, unread badges, light theme |
| `02-expanded-dark.png` | Expanded card, dark theme |
| `03-unread-empty.png` | Unread filter empty state |
| `04-loading.png` | 5-second skeleton loading |
| `05-error.png` | Friendly error + Retry |
| `06-bangla.png` | Bangla locale |
| `07-debug-tools.png` | Developer tools sheet |

## Features

- **Notice board** with category, relative publish time, and an expandable body.
- **Read state**
  - Open a notice to mark it read immediately (optimistic), with automatic
    rollback to the exact previous card if the save fails.
  - "Mark all read" with the same optimistic/rollback behaviour and a guard
    while other saves are in flight.
  - Unread count derived from one source of truth; it updates the header badge
    and the Unread filter chip at the same instant.
  - Read flags persist through app restarts, merged over server data so a fresh
    mock server cannot resurrect a notice the student already read.
- **Filters**: All and Unread, with an empty state for each.
- **Pull to refresh** keeps the current list on screen; failures surface as a
  snackbar instead of destroying the data.
- **Loading**: a skeleton list that mirrors the real card layout.
- **Errors**: a friendly, localized error state with a single Retry action.
  Technical details stay in logs.
- **English and Bangla** with natural Bangla copy, switchable in the header and
  persisted.
- **Light and dark** Material 3 themes built from centralized design tokens
  (primary `#0891B2`, light primary `#E6F6FA`, text `#0F2530`, error `#E5484D`).
- **Accessibility**: semantic labels for unread notices, filters, language and
  theme switches; unread state is conveyed by five independent visual signals so
  it survives greyscale.
- **Debug tools** (debug builds only) to force every state for review.

## Architecture

Feature-first clean architecture:

```
lib/
  app/            # composition root, router, theme assembly, initializer
  core/           # network (Dio + mock server), storage, errors, theme,
                  # localization, widgets, utils
  features/
    notices/
      domain/     # entities, repository contract, use cases (no Flutter)
      data/       # Dio data source, SharedPreferences data source, models,
                  # repository implementation, mock seed loader
      presentation/  # controllers, providers, screen, view, widgets
  shared/         # AppLocale, AppScaffold, LanguageSwitcher, DebugToolsSheet
  main.dart       # startup: localization, storage, dependency graph, runApp
test/
  core/           # storage tests
  features/notices/  # repository, controller and widget tests
  support/        # hand-written fakes and notice builder
```

Dependency rule: `presentation` depends on `domain`, `data` depends on `domain`,
`domain` depends on nothing Flutter-specific. The composition root
(`app/app_initializer.dart`) is the only place that constructs `Dio`,
`MockApiServer`, data sources and the repository.

Read `docs/architecture.md` for the full rationale, data flow and the
optimistic-update sequence.

## Getting started

Requires Flutter 3.44 / Dart 3.12 (the project was built and verified with
Flutter 3.44.8, Dart 3.12.2).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so code generation
is only needed after changing a Freezed class, a JSON model, or an annotated
provider.

### Configuring the mock delay

The default GET delay is **5 seconds** so the skeleton state is visible during
assessment. It can be changed per run:

```bash
flutter run --dart-define=MOCK_GET_DELAY_MS=300
flutter run --dart-define=MOCK_GET_DELAY_MS=0 --dart-define=MOCK_SAVE_DELAY_MS=0
```

## Mock API

`lib/core/network/mock_api_server.dart` is an in-memory JSON store seeded from
`assets/data/notices.json` (8 fictional notices, 4 unread). It is mounted as a
Dio `HttpClientAdapter`, so the app talks real HTTP through `Dio` while never
leaving the device.

| Method | Path | Behaviour |
| --- | --- | --- |
| `GET` | `/notices` | Returns all notices after the GET delay. Supports `?filter=unread`. |
| `POST` | `/notices/{id}/read` | Marks one notice read after the SAVE delay. |
| `POST` | `/notices/read-all` | Marks every notice read and returns `{ "updated": n }`. |

Failure injection returns HTTP 500 with a JSON error body, which the network
layer maps to a typed failure.

## Debug states

A bug icon appears in the header **only in debug builds** (`kDebugMode`). It
opens the developer tools sheet with three switches and the current delay:

1. **Fail next GET once** — the next fetch fails with a server error and the
   switch resets. Use it, then pull to refresh or press Retry to see the error
   state; the next attempt succeeds.
2. **Fail next SAVE once** — the next read save fails, so the optimistic card
   flips back and a snackbar offers Retry. Use it, then tap an unread card.
3. **Return an empty notice list** — fetches return no notices until the switch
   is turned off. Use it, then pull to refresh to see the "No notices yet" state.

All three are one-shot or device-local; none exist in release builds. The same
states can also be produced by running with the delay overrides above.

## Localization and theme

- Translation assets: `assets/translations/en.json`, `bn.json`.
- Locale is owned by `LocaleController` (Riverpod), persisted through
  `LocalStorageService`, and bridged into `easy_localization` via
  `context.setLocale`.
- Theme mode is owned by `ThemeModeController`, persisted, and toggled from the
  header. Default mode is `system`; the toggle switches explicit light/dark.
- Dates use `intl`; Bangla date symbols are initialized at startup.

## Tests

```bash
flutter analyze
flutter test
```

The suite covers:

- repository read-state merging, unread filtering, persistence and typed errors;
- controller loading, retry, optimistic mark-one, rollback, double-tap guards,
  mark-all rollback, refresh behaviour, and derived counts;
- the widget flows: skeleton, unread count, expand-and-read, filters, empty
  states, mark all, error + retry, failed save + snackbar retry;
- local storage persistence and corrupted-data recovery.

`flutter test` was last run green with **42 tests**.

## Deliberate deviations

- `freezed` is pinned to `^4.0.0-dev.3`. The current stable 4.0.3 requires Dart
  ≥ 3.13, while this workspace runs Dart 3.12.2; the prerelease supports 3.12
  and generates against the same `freezed_annotation` 3.x API.
- `riverpod_lint` / `custom_lint` are omitted for the same Dart-version reason.
  `flutter analyze` with the project's stricter lint set is the static gate.
- No custom fonts are bundled; the theme tunes the system font sizes, weights
  and line heights instead, keeping the APK small and rendering Bangla with the
  platform font.
- The mock backend is split into a server (state, delays, failures) and an
  adapter (Dio bridge) so the same feature code would work against a real API by
  swapping one line in `app_initializer.dart`.
