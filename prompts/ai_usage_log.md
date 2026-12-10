# AI usage log

This file records how AI was used while building Notice 101. It is written to be
accurate about what was generated, what was corrected, and what was verified.

## Tooling

- Agent: OpenCode coding agent (model: DeepSeek V4.1 Flash Free) running in the
  project workspace on macOS.
- Human: supplied the assessment brief, chose the project directory and
  branding, reviewed running builds, and gave mid-task direction.
- Environment: Flutter 3.44.8 / Dart 3.12.2, Android emulator.

## How the work was split

1. **The human wrote the brief.** It specified the feature set, feature-first
   clean architecture, Riverpod codegen, GoRouter, Dio mock API with a 5-second
   GET delay, Freezed, easy_localization (en/bn), optimistic updates with
   rollback, persistence, tests, docs, screenshots and at least three commits.
2. **The agent scaffolded and implemented.** It created the Flutter project,
   resolved dependency versions against the installed SDK, wrote the assets
   (translations and seed data), core utilities, the notices feature, the app
   shell, tests and documentation.
3. **The human reviewed the result in the editor and gave changes.** They asked
   for three structural edits (see "Human-directed changes" below). The agent
   applied them and re-ran the gates.

## Human-directed changes

- Remove `lib/bootstrap.dart` and start the app directly from `main.dart`.
- Remove all comments from the app's hand-written Dart files.
- Keep the board layout — the watches, header, filter chips and content
  area — inside `NoticesScreen`, and move its user-action handlers (tap,
  mark all, refresh, retry) out of the screen into `NoticeBoardActions`.
  Rendering of the loading/error/empty/list states lives in the separate
  `NoticeBoardContent` widget.

## Corrections made during implementation

- **Freezed version.** `freezed` 4.0.3 stable requires Dart ≥ 3.13. This
  workspace runs Dart 3.12.2, so the agent pinned `freezed: ^4.0.0-dev.3`, which
  generates against the same annotation API. Documented in the README.
- **Riverpod 3 API.** The first controller draft used Riverpod 2 idioms. It was
  rewritten for Riverpod 3.5: `AsyncValue.value` instead of `valueOrNull`,
  `ProviderScope(retry: ...)` to disable auto-retry, and `@Riverpod(keepAlive:
  true)` for long-lived controllers. Lint and runtime behaviour were checked
  against the installed 3.5.0 source.
- **Dio 5 exception types.** `DioExceptionType.transformTimeout` was added to
  the timeout mapper after analysis flagged an unhandled case.
- **Test isolation.** Widget tests initially shared `easy_localization` state
  across tests, leaving the second test with an empty widget tree. The fix was
  to preload the translation JSON once in `setUpAll` and inject it through a
  small `AssetLoader`, plus a fresh `ProviderScope` per pump. This is documented
  in `docs/architecture.md`.
- **Analyzer/lint fixes.** Unused imports, `prefer_initializing_formals`,
  unnecessary non-const constructors and trailing-comma rules were fixed until
  `flutter analyze` reported no issues.

## Later refinement rounds

After the first pass, the developer reviewed the app on a device and directed
several rounds of changes. Each was implemented, tested and re-verified on the
emulator rather than only described:

- A header badge overflow found on device (the badge was squeezed by
  `Flexible`) was fixed and covered by a 320px widget test.
- A UI/UX audit pass: centralized switch theming so the developer-tools
  switches are visible in both modes, left-aligned filter chips on a
  consistent content boundary, proper bottom-sheet behaviour, and
  narrow-screen (320px/360px) widget tests.
- Snackbar retry reliability: retry actions no longer depend on a captured
  context staying mounted, the snackbar duration was raised, and a refresh
  retry now shows a "Refreshing notices…" confirmation while the 5-second
  fetch runs. Mark-all and refresh snackbar-retry widget tests were added.
- Header utilities were moved twice at the developer's direction: first to
  the top row, then definitively to the right of the language toggle in the
  title row.
- The developer supplied a final five-notice dataset (classes/exams/general)
  which replaced the original seed; Bangla spacing artifacts from copying
  were normalized without changing the wording. Category filter chips
  (Exams, Classes, General) were added, the eyebrow/subtitle/header unread
  badge were removed, the title became just "Notices", and the attachment
  indicator was removed from cards.
- A final audit removed dead code that no longer had a caller (attachment
  field/getter, unused translation keys, an unused constant and an unused
  debug reset method) and caught a real bug: an empty server response used
  to wipe persisted read states. That is now guarded and regression-tested.

## What was verified (and what was not)

Verified by running:

- `dart run build_runner build --delete-conflicting-outputs` — 19 outputs.
- `dart format .` — applied.
- `flutter analyze` — no issues.
- `flutter test` — 48 tests pass (repository, controller, widget, storage).
- `flutter build apk --debug` — APK built successfully.

Verified in this repository:

- Screenshots. Eleven captures in `docs/screenshots/` taken from the debug
  build on the Android emulator (`emulator-5554`): loading skeleton within
  the 5-second delay, list, expanded-in-place, dark theme, Bangla, save
  rollback snackbar, unread-empty, empty board, load error with Retry,
  developer tools, and read states surviving a restart. Failure states were
  triggered with the in-app developer tools (the mock API runs in-process,
  so toggling the device network has no effect). Debug failure switches
  were later made persistent across restarts so the full error state can be
  armed and then shown on the next launch.

Not verified in this repository yet:

- A physical-device run. Behaviour was verified by the widget tests, the debug
  APK build and emulator runs during development, plus the developer's own
  device run that surfaced a header overflow (fixed and covered by a
  narrow-screen widget test).

## Honesty notes

- The mock API is simulated inside the app. It is not a hosted service.
- The 5-second delay is the default for the assessment experience and can be
  overridden with `--dart-define`.
- The AI did not invent test results, screenshots or commits. The numbers above
  come from commands run in this workspace.
- Bangla copy was generated and reviewed for natural phrasing; it is not a
  professional translation.
