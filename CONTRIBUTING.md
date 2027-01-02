# CONTRIBUTING.md

## Local checks

After cloning, activate the Git hooks once:

```sh
git config core.hooksPath scripts/hooks
```

Each commit checks its Conventional Commit subject, Dart formatting, static
analysis, and the full Flutter test suite. The widget-preview compile check
also runs when staged changes touch app code, assets, or Flutter configuration.

Before a push, the same local checks run again. The widget-preview check runs
before a push only when the pushed changes affect app code, assets, or Flutter
configuration. Documentation-only changes skip the widget-preview compile.
Local hooks do not build APKs. Local preview checks reuse the existing ignored
scaffold; if it becomes stale after changing preview declarations, run
`flutter widget-preview clean` before retrying.

## CI

GitHub Actions runs on pull requests and pushes to main. The `verify` check
reports the result even when only Markdown or files under `docs/` change.
Those changes skip Flutter setup, quality checks, previews and APK builds.

App changes run formatting, analysis, tests and widget previews in parallel
with the Android build. Test-only changes run just formatting, analysis and
tests. Android-only changes run just the Android build.

Routine Android builds produce an ARM64 APK and an x86-64 APK for the emulator.
Manual runs on branches run all checks. These builds do not create GitHub releases.

## GitHub releases

After a change merges to `main`, CI reads the version from `pubspec.yaml`.
Eligible versions use patch steps `0`, `2`, `4`, `6`, and `8`, then continue
at patch `0` of the next minor version. For example, `0.0.8` can be followed
by `0.1.0`. CI creates the matching GitHub tag and release after checks pass.
Pull requests and other commits never publish releases.

Add `-beta` to mark a GitHub prerelease, such as `v0.0.8-beta`. Tags without
the suffix create normal GitHub releases. An eligible tag builds and uploads
one ARM64 APK for GitHub distribution. CI also builds and smoke-tests an
x86-64 APK in the emulator. This avoids shipping a universal APK containing
native libraries for multiple architectures. CI assigns the Android build number from the release
workflow run, so ordinary commits do not advance the published build number.
The APK uses the current debug signing configuration. It is suitable for
GitHub beta distribution but is not ready for Google Play publishing.

Before building, CI checks whether GitHub already has a release for the exact
version tag. If it does, CI skips the APK build and publish steps while still
running the quality checks. A first release is published only after its APK builds
successfully and passes the Android smoke check. The emulator installs the APK,
completes onboarding, reaches Home and opens the first lesson. A timeout or
failed assertion fails the Android job and blocks publication.

The current app version is `0.0.8-beta+1`. This records the beta version and
initial Android build number. It does not publish anything by itself.
