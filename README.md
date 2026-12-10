# Notice 101

A student notice board built with Flutter. Students browse announcements,
filter them by read status or category, open a notice to read it in place,
and mark everything as read — with optimistic updates that roll back if the
API rejects a save.

The app talks to a **mock API that runs inside the app** (no backend, works
offline), but the boundaries are real: Dio with a custom `HttpClientAdapter`,
repository interfaces, use cases returning `Result`, and a presentation layer
that never imports `data/`.

## Screenshots

Captured from the debug build on an Android emulator; see
[`docs/screenshots/`](docs/screenshots/) and its README for how each state was
triggered.

| File | State |
| --- | --- |
| `01-loading.png` | Skeleton placeholders during the 5-second GET delay |
| `02-list-all.png` | All filter; unread notices marked without colour alone |
| `03-expanded.png` | Notice opened in place (Bangla), marked read instantly |
| `04-dark.png` | Dark theme |
| `05-bangla.png` | Bangla locale |
| `06-rollback-snackbar.png` | Failed save rolled back, snackbar offers Retry |
| `07-unread-empty.png` | Unread filter empty state ("You're all caught up!") |
| `08-empty-all.png` | Empty board ("No notices yet") |
| `09-error.png` | Load failure with friendly message and Retry |
| `10-debug-tools.png` | Developer tools sheet |
| `11-after-restart.png` | Read states survived an app restart |

## Features

- **Notice list** with category, publish time and expand-in-place reading —
  there is no separate detail screen.
- **Filter chips**: All, Unread, Exams, Classes, General — each with a live
  count badge.
- **Read state**
  - Tapping a notice expands it and marks it read immediately (optimistic);
    if the save fails, that one card rolls back to unread and a snackbar
    offers Retry.
  - "Mark all read" with the same optimistic/rollback behaviour.
  - Double-tap protection while a save is in flight.
  - Read flags persist across restarts in local storage and are merged over
    server data on every fetch.
- **Unread is obvious without colour alone**: dot, NEW badge, bold title,
  tinted surface and a left accent bar.
- **Pull to refresh** keeps the current list on screen; a failed refresh
  shows a snackbar with Retry (with a "Refreshing notices…" confirmation
  while it runs) instead of destroying the data.
- **Skeleton loading** mirroring the real card layout during the 5-second
  mock GET delay.
- **Friendly empty and error states**, fully localized — technical details
  stay in the logs, never in the UI.
- **English and Bangla** (natural Bangla copy), switchable in the header.
- **Light and dark** Material 3 themes from centralized design tokens
  (primary `#0891B2`, primary light `#E6F6FA`, text `#0F2530`, error `#E5484D`).
- **Developer tools** (debug builds only) to force the failure, empty and
  rollback states for review.

## Architecture

Feature-first clean architecture:

```
lib/
  main.dart                 startup: localization, storage, dependencies, runApp
  app/                      composition root, router, theme assembly
  core/                     network (Dio + mock server), storage, errors,
                            theme tokens, localization, shared widgets
  features/
    notices/
      domain/               Notice entity, repository contract, use cases
      data/                 Dio + SharedPreferences data sources, models,
                            repository implementation, mock seed loader
      presentation/         controller, providers, screen, widgets
  shared/                   AppLocale, AppScaffold, LanguageSwitcher,
                            DebugToolsSheet
test/
  core/                     storage
  features/notices/         repository, controller, widget tests
  support/                  fakes and builders
```

Dependency rule: `presentation → domain`, `data → domain`, and `domain` knows
nothing about Flutter or Dio. `app/app_initializer.dart` is the only place
that constructs `Dio`, the mock server, data sources and the repository.

See [`docs/architecture.md`](docs/architecture.md) for the full rationale,
including the optimistic-update flow and error handling.

## Mock API

`assets/data/notices.json` contains 5 fictional notices (2 unread) in the
categories `classes`, `exams` and `general`. `MockApiServer` loads them into
an in-memory JSON store and serves them through a Dio `HttpClientAdapter`, so
the app makes real HTTP calls through Dio without leaving the device.

| Method | Path | Behaviour |
| --- | --- | --- |
| `GET` | `/notices` | All notices after the GET delay (default 5s). Supports `?filter=unread`. |
| `POST` | `/notices/{id}/read` | Marks one notice read after the SAVE delay (default 0.9s). |
| `POST` | `/notices/read-all` | Marks every notice read; returns `{ "updated": n }`. |

The GET delay is 5 seconds by default so the skeleton state is visible during
assessment. Override per run:

```bash
flutter run --dart-define=MOCK_GET_DELAY_MS=300
flutter run --dart-define=MOCK_GET_DELAY_MS=0 --dart-define=MOCK_SAVE_DELAY_MS=0
```

## Debug states

A bug icon sits in the header next to the theme toggle **only in debug
builds** (`kDebugMode`). It opens the developer tools sheet:

1. **Fail next GET once** — pull to refresh to see the refresh-failed
   snackbar, or arm it and restart the app to see the full error state on
   first load. Retry then loads the list.
2. **Fail next SAVE once** — tap an unread notice (or "Mark all read"): the
   optimistic update rolls back and a snackbar offers Retry.
3. **Return an empty notice list** — pull to refresh to see "No notices yet".

Switches persist across restarts (so an armed failure survives relaunching),
and the two fail switches are one-shot: each clears itself when the request
consumes it. None of this exists in release builds.

## Localization and theme

- Translations: `assets/translations/en.json` and `bn.json`, via
  `easy_localization`. The selected locale is a Riverpod controller, persisted
  to device storage.
- Theme mode likewise: persisted, `system` by default, header toggle switches
  explicit light/dark.
- All colours, spacing, radii and text styles live in `lib/core/theme/`
  (`AppColors`/`AppPalette`, `AppSpacing`, `AppRadius`, `AppTextStyles`) —
  widgets never hard-code colours.

## Running

Requires Flutter 3.44 / Dart 3.12 (built and verified with Flutter 3.44.8,
Dart 3.12.2).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # only after codegen changes
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so a fresh clone
runs without code generation.

## Tests

```bash
flutter analyze
flutter test
```

48 tests cover the repository (read-state merging, typed errors, persistence),
the controller (optimistic updates, rollbacks, double-tap guards, refresh),
the widgets (skeleton, filters incl. categories, expand-and-read, mark-all,
error/empty states, snackbar retries for save/mark-all/refresh, developer
tools switches, narrow-screen layout) and local storage.

## Deliberate deviations

- `freezed` is pinned to `^4.0.0-dev.3`: stable 4.0.3 needs Dart ≥ 3.13 while
  this workspace runs Dart 3.12.2. The prerelease generates against the same
  `freezed_annotation` API.
- `riverpod_lint`/`custom_lint` are omitted for the same Dart reason;
  `flutter analyze` with the project's stricter lint set is the static gate.
- No custom fonts are bundled; system fonts are tuned via `AppTextStyles`,
  which also keeps Bangla rendering on the platform font.
- Turning the device network off has no effect (the mock API is in-process);
  use the developer tools switches to review failure states.

AI involvement in building this project is recorded honestly in
[`prompts/ai_usage_log.md`](prompts/ai_usage_log.md).
