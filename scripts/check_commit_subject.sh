#!/usr/bin/env sh
set -eu

subject=${1-}
pattern='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9][a-z0-9._/-]*\))?(!)?: .+'

if printf '%s\n' "$subject" | grep -Eq "$pattern"; then
  exit 0
fi

printf 'Invalid commit subject: %s\n' "$subject" >&2
printf 'Use: type(scope): summary (for example, feat(forms): validate input)\n' >&2
exit 1
