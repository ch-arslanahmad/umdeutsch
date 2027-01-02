# CI release postmortem

## Impact

The first automatic beta release attempt did not publish an APK. The required Android job failed, so the final verification job failed and GitHub skipped publication.

## Cause

The workflow tried to boot an ARM64 Android emulator on an x86-64 hosted runner. The emulator never registered with ADB and timed out before installing or launching the app. APK compilation and Flutter quality checks had passed.

## Resolution

The release build now produces an ARM64 APK for distribution and a separate x86-64 APK for emulator smoke testing. The emulator installs the x86-64 build and exercises onboarding, Home, and the first lesson. Only the ARM64 APK is attached to the GitHub Release.

A rerun completed successfully. Android build and smoke test passed, quality checks passed, final verification passed, and the publish job completed.

## Follow-up

The smoke test covers one first-run path. It does not replace broader device testing or cover every app feature.
