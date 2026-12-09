# Screenshots

No screenshots are checked in yet. Capture them from a running build.

## Setup

```bash
flutter pub get
flutter run          # 5-second GET delay by default
```

Use a 390×844 logical-pixel device (Pixel-class emulator) so the captures match
each other. Keep the system text scale at 100%.

## Capture list

1. `01-all-light.png` — All filter, at least two unread cards visible, light
   theme.
2. `02-expanded-dark.png` — tap an unread card to expand it, then use the header
   moon/sun button to switch theme. Capture the expanded body.
3. `03-unread-empty.png` — mark all read, switch to the Unread filter.
4. `04-loading.png` — pull to refresh and capture within the 5-second window.
5. `05-error.png` — open Developer tools, enable "Fail next GET once", close the
   sheet, pull to refresh. Capture the error state with Retry.
6. `06-bangla.png` — switch the header language toggle to `বাং`.
7. `07-debug-tools.png` — open the bug icon in the header.

## Commands

Android emulator:

```bash
adb shell screencap -p /sdcard/notice101.png
adb pull /sdcard/notice101.png docs/screenshots/01-all-light.png
```

iOS simulator:

```bash
xcrun simctl io booted screenshot docs/screenshots/01-all-light.png
```

Rename each file to match the list above. Do not commit placeholder images.
