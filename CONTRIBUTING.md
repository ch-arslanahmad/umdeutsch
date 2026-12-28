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

GitHub Actions repeats commit-subject validation, formatting, analysis, and
tests on pushes and pull requests. It compiles widget previews only when app
code, assets, or Flutter configuration changed. CI alone builds split release
APKs and reports their sizes.
