#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

if [ "${1-}" = "--clean" ]; then
  flutter widget-preview clean
elif [ -n "${1-}" ]; then
  printf 'Unknown widget-preview option: %s\n' "$1" >&2
  exit 2
fi

log_file="$(mktemp)"
setsid flutter widget-preview start --web-server >"$log_file" 2>&1 &
preview_pid=$!

cleanup() {
  kill -TERM -- "-$preview_pid" 2>/dev/null || true
  wait "$preview_pid" 2>/dev/null || true
  rm -f "$log_file"
}
trap cleanup EXIT INT TERM

for _ in $(seq 1 300); do
  if grep -q 'is being served at http' "$log_file"; then
    cat "$log_file"
    printf 'Widget preview compiled successfully.\n'
    exit 0
  fi

  if grep -Eq 'Error when reading|Error:|Failed to compile application|Exception:' \
    "$log_file"; then
    cat "$log_file" >&2
    exit 1
  fi

  if ! kill -0 "$preview_pid" 2>/dev/null; then
    wait "$preview_pid" || true
    cat "$log_file" >&2
    printf 'Widget preview stopped before it served the app.\n' >&2
    exit 1
  fi

  sleep 1
done

cat "$log_file" >&2
printf 'Widget preview did not finish compiling within 300 seconds.\n' >&2
exit 1
