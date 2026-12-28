#!/usr/bin/env bash
set -euo pipefail

run_widget_preview=0
clean_widget_preview=0

for argument in "$@"; do
  case "$argument" in
    --widget-preview) run_widget_preview=1 ;;
    --clean-widget-preview) clean_widget_preview=1 ;;
    *)
      printf 'Unknown verification option: %s\n' "$argument" >&2
      exit 2
      ;;
  esac
done

dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

if [ "$run_widget_preview" -eq 1 ]; then
  if [ "$clean_widget_preview" -eq 1 ]; then
    ./scripts/verify_widget_preview.sh --clean
  else
    ./scripts/verify_widget_preview.sh
  fi
elif [ "$clean_widget_preview" -eq 1 ]; then
  printf '%s\n' '--clean-widget-preview requires --widget-preview' >&2
  exit 2
fi
