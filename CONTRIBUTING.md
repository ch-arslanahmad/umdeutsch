# Contributing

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

Regular builds produce an ARM64 release APK. Tags run all checks and build
split release APKs for ARM32, ARM64 and x86-64. Manual runs on branches run
all checks with ARM64. CI reports the size of each APK.
