# Notice 101 — Architecture Notes

I built Notice 101 as a student notice board that runs entirely against a
mock API, but is structured the way I would structure it against a real
backend. This document explains what I built, why I made the decisions I did,
and where I deliberately stopped. If you fork this and replace one class in
`lib/app/app_initializer.dart`, the app talks to a real server and everything
above the data layer keeps working.

Development process, including where I used AI assistance, is recorded in
[`../prompts/ai_usage_log.md`](../prompts/ai_usage_log.md).

## The goal I set myself

The brief had hard constraints that shaped every decision:

- Notices come from a mock API answered after a **5-second delay**, so the
  loading skeleton is a real state, not a spinner flashed for a frame.
- Marking a notice read must be **optimistic with rollback** — the UI updates
  instantly, and if the save fails the card becomes unread again with a
  friendly snackbar, never a raw error.
- Read state must **survive an app restart**.
- The app must work in **English and Bangla**, light and dark.
- Loading, empty and error states must all be reachable and reviewable.

My goal was to satisfy those constraints without painting myself into a
corner: no fake loading states, no silent failures, and no state that only
exists in a screenshot. Every failure path in the app can be triggered on a
device from the debug-only developer tools sheet.

## What the app does today

- Lists 5 notices from `assets/data/notices.json` (categories: `classes`,
  `exams`, `general`; 2 unread at seed).
- Filter chips: All, Unread, Exams, Classes, General, each with a live count.
- Tapping a card expands it in place and marks it read instantly; the unread
  count drops at once. There is no detail screen.
- "Mark all read" in the header, with the same optimistic behaviour.
- Pull-to-refresh, a skeleton list that mirrors the real cards, friendly
  empty states per filter, and a full-screen error state with Retry.
- English/Bangla and light/dark toggles in the header, both persisted.

## How it is put together

Feature-first clean architecture. The dependency arrow only ever points
inward:

```
presentation ──▶ domain ◀── data
     ▲                        ▲
     └────── core ────────────┘
```

- `lib/features/notices/domain/` — `Notice` entity, `NoticeRepository`
  contract, and three use cases (`GetNotices`, `MarkNoticeAsRead`,
  `MarkAllNoticesAsRead`) returning `Result<T>`. No Flutter, no Dio.
- `lib/features/notices/data/` — `NoticeModel` (Freezed +
  `json_serializable`, separate from the entity so API field names never leak
  into the domain), a Dio data source, a `SharedPreferences` data source, and
  `NoticeRepositoryImpl`, which is where server/local merging lives.
- `lib/features/notices/presentation/` — `NoticesController`
  (`AsyncNotifier`), derived providers, screen and widgets. Presentation
  imports `domain` only; it never touches Dio or storage directly. User-event
  handling (snackbars, retries) sits in `NoticeBoardActions` so screens stay
  layout-only.
- `lib/core/` — the mock HTTP stack, typed errors, storage, theme tokens,
  localization and shared widgets.
- `lib/app/app_initializer.dart` — the single composition root. `main.dart`
  calls it, then overrides two providers (`localStorageServiceProvider`,
  `appDependenciesProvider`) with the built objects. Tests override the
  use-case providers with fakes and run the rest of the graph unchanged.

## Decisions I made, and why

**One state object for the board.** `NoticesState` holds the list, the set of
notice ids with a save in flight, and an `isMarkingAll` flag. The unread count
is derived from that one list, so the header, the Unread chip and the cards
can never disagree. I kept the selected filter and the expanded card id in
separate providers because changing them shouldn't rebuild (or refetch) the
board.

**Optimistic updates with scoped rollback.** Marking one notice read flips it
immediately, remembers the previous instance, and on failure restores only
that instance — a concurrent change to another card survives. Mark-all
snapshots the whole list and restores it wholesale on failure. Guards: a
pending id ignores a second tap, mark-all is blocked while any save is
pending, single marks are blocked while mark-all runs, and pull-to-refresh is
ignored during a save (a slow response can't visually undo an in-flight
write; pending ids are re-applied after a refresh completes).

One UX detail I handled deliberately: in the Unread filter, a card I just
opened stays on screen while expanded even though it is now read. Ripping it
out from under the reader would be hostile; it leaves when collapsed or when
the filter changes, while the count still drops immediately.

**Local read flags win over the server.** On load, the repository overlays
persisted read flags onto the API's `is_read` values and writes the merged
snapshot back. Local-first matters because the mock server reseeds on every
launch — without the overlay, restarting the app would un-read notices.
Persisting the full merged snapshot is also what makes "mark all read"
correct for every known id, not just the visible filter. One bug I found in
my own audit: an empty server response used to overwrite the snapshot with an
empty map and wipe read history. An empty response now skips the snapshot
write, with a regression test.

**A failed local write after a successful server save is not fatal.** The
server is the authority; rolling the UI back at that point would make the app
disagree with the backend. I log it and keep the in-memory state. The reverse
order — never writing locally when the server rejects — is strict.

**Errors are typed end to end.** Data sources throw `AppException`
(network/timeout/server/parsing/storage, with status code and cause);
`ErrorMapper` converts Dio and unknown errors; the repository converts to
`AppFailure` at the domain boundary; use cases return
`Success`/`Failure`; the controller surfaces `AppFailure` as its
`AsyncValue` error; the UI renders `failure.messageKey` through
localization. The raw exception string never reaches the screen.

**Riverpod auto-retry is off.** Riverpod 3 retries failing providers by
default, which would hide a failed first load behind an endless skeleton.
`ProviderScope(retry: ...)` returns null so failures stay visible until the
student presses Retry. I also use `@Riverpod(keepAlive: true)` for the
controller and derived providers — the board is long-lived, and refetching on
rebuild would flicker the 5-second skeleton back in.

**The mock backend is two pieces.** `MockApiServer` owns the in-memory JSON
store, the delays (5s GET, 0.9s SAVE, overrideable via `--dart-define`) and
failure injection. `MockApiAdapter` only bridges that to Dio's
`HttpClientAdapter`, so the app makes genuine HTTP calls through Dio and the
network layer stays Flutter-free and testable. The server is seeded from
`assets/data/notices.json` at bootstrap — the composition root is the only
place that touches the asset bundle.

**Debug failure flags persist across restarts.** This surprised me, but
without it the full-screen error state is unreachable on a device: process
death resets in-memory flags, so arming "fail next GET" and relaunching would
silently lose it. Persisting the three developer switches (they are visible
in the sheet on relaunch, and the fail switches are one-shot — consumed by
the next request) makes every state reviewable. The sheet itself only exists
in debug builds.

**One locale store, not two.** `easy_localization` wants to persist the
locale itself; I set `saveLocale: false` and let my Riverpod
`LocaleController` own it through `LocalStorageService`, bridging with
`context.setLocale`. `startLocale` is read from storage before the first
frame, so a Bangla user never sees an English flash.

**Switches are themed centrally, not per-widget.** My first developer sheet
used default switch colours and the OFF thumb nearly vanished against the
sheet surface. The fix was a `SwitchThemeData` in `app_theme.dart` built from
the palette tokens (visible track/thumb/outline for on, off and disabled in
both brightnesses), so the sheet tiles stay dumb `Switch.adaptive`s.

**Freezed is pinned to a dev release, and I documented why.** `freezed`
4.0.3 stable needs Dart ≥ 3.13; this workspace is Dart 3.12.2, and
`riverpod_generator` 4.0.10 pins the analyzer range that the dev build
supports. The generated API surface is identical, so this costs nothing.
Same reason `riverpod_lint`/`custom_lint` are absent — `flutter analyze`
with stricter lints is my static gate. No custom fonts either: tuned system
text styles are smaller, faster, and Bangla renders with the platform font.

## What I deliberately left out

- **A real backend.** The swap point is the adapter in `app_initializer.dart`;
  everything above it (repository contract, use cases, optimistic controller)
  is backend-agnostic already.
- **Pagination.** Five notices don't need it, and paging would complicate the
  optimistic snapshot logic (mark-all currently covers every known id). With
  a real API I'd page the fetch and scope mark-all per page/server-side.
- **Swipe gestures.** Mark-read/unread by swipe with undo conflicts with the
  pending-save guards and would need its own rollback story. The tap-to-open
  model already covers the required interaction.
- **Server-side filtering/counts.** Filtering is client-side over the fetched
  list, which keeps chip counts instant and correct even mid-rollback.

## How I verified it

- **48 tests** (`flutter test`): 12 repository (merge precedence, snapshot
  persistence incl. the empty-response regression, typed failures), 15
  controller (optimistic apply/rollback, double-tap guards, mark-all
  snapshot restore, refresh behaviour, derived counts), 14 widget (skeleton,
  expand-and-read, each filter incl. categories, mark-all, error + Retry,
  snackbar retries for save/mark-all/refresh, developer-switch toggles at
  360px, header overflow at 320px), 7 storage (persistence across restarts,
  corrupted-data recovery).
- **On an emulator**, I captured all eleven screenshots in
  `docs/screenshots/` from the debug build and viewed each one: skeleton
  inside the 5-second delay, both empty states, the load error and its
  Retry, the save-rollback snackbar, dark mode, Bangla, and read states
  surviving a force-stop/relaunch.
- **Layout audit passes** caught the issues in my own first build: a header
  badge squeezed by `Flexible` (overflow at 320px — fixed by giving the badge
  its natural width and letting the button flex instead), invisible switch
  thumbs, and filter chips floating centre because the screen `Column`
  centre-aligned them. Each fix has a test or a screenshot above.

## If I had another week

1. Swap the mock adapter for the real API, add auth token handling in the Dio
   interceptor, and move counts/filtering server-side.
2. Page the notice list and rework mark-all around server-confirmed ids.
3. Swipe to mark read/unread with an undo snackbar, reusing the existing
   rollback machinery.
4. Golden tests for the card and sheet in both themes and locales.

The honest development log — including the AI assistance I used and the
corrections made along the way — is in
[`../prompts/ai_usage_log.md`](../prompts/ai_usage_log.md). Everything claimed
above is verifiable in this repository: run `flutter analyze` and
`flutter test`, or open the app and trigger each state from the bug icon.
