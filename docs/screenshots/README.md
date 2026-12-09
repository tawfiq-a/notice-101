# Screenshots

Captured from the debug build on an Android emulator (`emulator-5554`,
1080×2400) with `adb exec-out screencap -p`. The mock API runs in-process, so
states are triggered with the developer tools sheet (bug icon in the header,
debug builds only) instead of toggling the device network.

## Captured set

| File | How it was triggered |
| --- | --- |
| `01-loading.png` | Fresh launch; captured within the default 5-second GET delay. Skeleton cards are visible. |
| `02-list-all.png` | Waited for the load. All filter shows 8 notices, 4 unread (dot, NEW badge, bold title, tinted surface, left accent). |
| `03-expanded.png` | Tapped a notice in Bangla: it expanded in place, marked read instantly, unread count dropped. Attachment chip visible in the body. |
| `04-dark.png` | Header theme toggle. |
| `05-bangla.png` | Header language switcher set to বাংলা. |
| `06-rollback-snackbar.png` | Developer tools → "Fail next SAVE once" on, closed the sheet, tapped an unread card. The save failed, the card rolled back to unread, and the snackbar offered Retry. |
| `07-unread-empty.png` | Marked every notice read, then selected the Unread filter. |
| `08-empty-all.png` | Developer tools → "Return an empty notice list" on, close, pull to refresh. |
| `09-error.png` | Developer tools → "Fail next GET once" on, restart the app: the first load fails and shows the friendly error state with Retry. Tapping Retry loaded the list. |
| `10-debug-tools.png` | Bug icon in the header; the empty-list switch is on (cyan track), the others off. |
| `11-after-restart.png` | After marking all read, force-stopped and relaunched: 0 unread, proving read states survive a restart. |

## Re-capture steps

```bash
flutter pub get
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

1. Clear app data for a fresh board: `adb shell pm clear com.notice101.notice101`
2. Launch, then immediately capture the skeleton (the delay is 5 seconds by
   default; override with `--dart-define=MOCK_GET_DELAY_MS=...` when running
   via `flutter run`).
3. For the empty and error states, use the developer tools sheet as described
   in the table above, then capture with:

```bash
adb exec-out screencap -p > docs/screenshots/<name>.png
```
