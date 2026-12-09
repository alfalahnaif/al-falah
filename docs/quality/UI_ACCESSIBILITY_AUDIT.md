# Task 010 UI and accessibility audit

**Date:** 2026-11-23 (Asia/Riyadh)

**Task 010 baseline:** PR #8 merged into `main` at `78ceb62` with 11 new widget tests. Task 010.1 originally investigated the previous `0162ee1` baseline; the findings below are integrated after that merge.

## Verified finding

### UI010-01 — Android emulator ANR during configuration changes

| Field | Record |
|---|---|
| Component | App runtime on Pixel 8 API 37 emulator; Home shown behind the dialog |
| Severity | **HIGH** — Android blocks interaction while the ANR dialog is present |
| Status | **OPEN — ROOT CAUSE UNKNOWN**; no application-code defect has been confirmed |
| Reproduction | Install the debug APK, launch at 1.0 text scale, switch system night mode, set system font scale to 2.0, and continue using or restarting the app. An ANR dialog appeared and recurred after choosing Wait. Exact trigger within the sequence is not isolated. |
| Environment | Flutter 3.50.0 / Dart 3.14.0; Android 17 API 37 Pixel 8 emulator, 1080 × 2400, 420 dpi; debug APK |
| Actual | Android displayed “الفلاح isn't responding.” The static 2.0 Home UI rendered behind it, but taps and Back could not be reliably validated. |
| Expected | Configuration changes and startup should leave the app interactive without an ANR. |
| Evidence | Local screenshots `build/task010-evidence/home-dark.png`, `home-dark-2x-restart.png`, `home-dark-2x-clear.png`; logcat: `ANR in com.example.al_falah`, reason `Input dispatching timed out (Application does not have a focused window)`. Direct `/data/anr` access was unavailable, but Task 010.1 recovered the original event through Android DropBox; see below. |
| Root cause | **Unknown.** The recovered trace identifies a window-focus timeout and native Android/Flutter-engine work, but no responsible Dart stack or specific application function. The Android 12 phone was locked, so cross-device reproduction is pending. |
| Fix applied | None. Changing app code without isolating the cause would be speculative. |
| Regression test | Task 010 added 11 widget tests in `test/widget/ui_validation_test.dart`, including 2.0 static layout and tab semantics. They cannot reproduce an Android process ANR; a device-level regression check is required after diagnosis. |
| Remaining limit | Reproduce on a stable emulator and an unlocked Android device, collect the missing System UI trace, and compare a minimal Flutter app under the same conditions before assigning cause. This finding blocks a clean device-level sign-off. |

## Task 010.1 investigation — 2026-11-23

### Confirmed reproduction observations

On the same Pixel 8 Android 17 / API 37 emulator and installed debug APK, the settled Home screen underwent three cycles each of theme-only, text-scale-only, and combined changes: six transitions per series, **18 transitions total**. After a ten-second wait per transition, Al-Falah had focus and the filtered ActivityManager log showed **0 Al-Falah ANR entries** in each series. Three default light/1.0 force-stop/launch baseline attempts also showed no Al-Falah ANR log, although `mCurrentFocus` was still null at the 12-second sample; Home became focused later. These samples do **not** reproduce or disprove the original ANR, and do not establish responsiveness throughout each wait. Exact sequences and counts are in the [validation matrix](UI_VALIDATION_MATRIX.md).

The emulator was then shut down and relaunched with `-no-snapshot-load -no-snapshot-save`. After boot, Al-Falah's `am start -W` reported `Status: timeout` and `WaitTime: 17360`; the app later gained focus without an Al-Falah ANR log. Android subsequently displayed an **Application Not Responding: com.android.systemui** dialog. It retained focus through six attempted theme, scale, and combined transitions. Those cold-boot comparisons are **BLOCKED**: setting commands ran, but app interaction could not be validated behind the System UI dialog. The System UI ANR trace and exact cause were not captured. An initial log request was rejected when automatic approval review hit a usage limit; a later approved retry waited for the disconnected emulator device and was canceled.

### Original Al-Falah ANR trace and resource snapshots

Task 010.1 recovered the original Task 010 event using `adb shell dumpsys dropbox --print data_app_anr`. The ignored local evidence copy is `build/task0101-evidence/dropbox-anr.txt` in the Task 010 checkout; it is not committed. The entry reports a five-second input-dispatch timeout because the application had no focused window. At the sampled instant, Android's main thread was in native `art::CheckJNI::NewRef` under Flutter-engine frames and the message loop. The Flutter raster thread was polling; an I/O thread was in emulator OpenGL `qemu_pipe_read`. The trace does not identify a responsible Dart stack or establish a blocked widget build.

The original event's CPU summary reported 98% for the app process (19% user, 79% kernel), 63% for `system_server`, and 29% for the emulator graphics composer over its sampling interval. In a later ANR-free settled run, `dumpsys meminfo` reported about 290 MB PSS / 413 MB RSS for Al-Falah, while `dumpsys gfxinfo` reported 25/25 janky Android frames (50th percentile 200 ms, 90th 500 ms). **Interpretation:** these snapshots are consistent with emulator/runtime pressure, but `gfxinfo` does not measure every Flutter frame and none of the figures establishes whether the root cause is in the app, Flutter engine, Android, or emulator host.

### Code review and missing evidence

`AlFalahApp` creates its `GoRouter` once in State and passes system theme mode to `MaterialApp.router`. `AppTheme` constructs theme data; `AppTypography` returns fixed text styles; `MainNavigationShell` uses the ambient text scaler for a simple one/two-row choice. The current Home and unavailable feature shells perform no file, network, database, or synchronous asset-loading work in `build`; Android `MainActivity` is the standard Flutter activity. No app-level loop, repeated router creation, blocking I/O, or external wait was found in these inspected paths. This review does not rule out unobserved application, engine, or platform behavior.

UI010-01 remains **OPEN — ROOT CAUSE UNKNOWN**. No production fix or ANR-specific regression test was made because no application defect was isolated. A complete System UI trace, stable-emulator and unlocked-device repetitions, and a minimal Flutter-app comparison remain necessary before assigning cause. There is no before/after fix claim.

### Verification history

The original Task 010.1 branch started before PR #8 and passed **55** then-present tests, `flutter analyze`, and an Android debug APK build. This is a valid historical result, not a regression; PR #8 subsequently added 11 widget tests.

On this integration branch based on merged PR #8 (`78ceb62`), `flutter pub get --enforce-lockfile --offline` completed without changing `pubspec.lock`; the Dart formatting check covered 25 files with zero changes; `flutter analyze` found no issues; `flutter test --no-pub --reporter expanded` passed **66/66 tests**, including Task 010's 11 new regression tests; and `flutter build apk --debug --no-pub` produced the debug APK. These checks do not close the Android process ANR. The earlier device scenarios were not rerun for this documentation integration.

## Areas without a verified UI defect

- The six tested widget viewport/scale combinations rendered four usable RTL tabs and the expected bar reflow without a Flutter layout exception. A 320 × 640 Home scroll/safe-area case passed. This is automated layout evidence, not screenshot inspection at every size.
- At the emulator's default scale, Home, Quran unavailable, Bookmarks unavailable, Adhkar unavailable, Settings and About were visually inspected. No clipping, overflow, or overlap was observed in those screenshots. The screen is a data-free foundation; actual reading and content are not certified.
- Flutter guideline checks passed for compact Home touch targets, labeled tap targets, and text contrast in light and dark. Existing component tests cover enabled/disabled buttons and icon labels; the new semantics test verifies one selected Arabic tab node. TalkBack, VoiceOver, actual keyboard traversal, and a full screen contrast assessment remain pending.
- Repeated widget Back sequences passed. A separate Android emulator Back-only reproduction returned from Quran to Home at default scale. A prior launcher screenshot was taken immediately after changing system night mode and does not establish a navigation bug.
- IBM Plex Sans Arabic remained the app theme family, with all four bundled font assets and license already checked by existing tests. Captured Arabic headings and labels were readable at default scale and in a clear 2.0 Home frame. Device glyph shaping, diacritic clearance, mixed-script punctuation, and screen-reader pronunciation need human review.
- Airplane-mode startup reached the current Home shell on the emulator. Core Quran reading is not implemented and therefore cannot pass an offline reading check.

## Change and release boundaries

No production source, dependency, religious content, license notice, native permission, network service, analytics, or CI workflow changed in Task 010 or this Task 010.1 documentation integration. PR #8's 11 tests and original quality record preserve the approved A2 design, four tabs, GoRouter 18.1.4, Lucide abstraction, and IBM Plex Sans Arabic. The recommendation is **CONDITIONAL GO for continued development only**; final device-level accessibility and runtime sign-off remains **NO-GO** while the HIGH-severity UI010-01 ANR is unexplained and TalkBack, VoiceOver, and physical-device checks remain pending. This is an unresolved runtime investigation, not a confirmed application-code defect. Religious and source approvals remain separate release gates.
