#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
while IFS= read -r -d '' f; do
  bash -n "$f" || fail=1
  if command -v shellcheck >/dev/null 2>&1; then shellcheck -x "$f" || fail=1; fi
done < <(find bin lib profiles scripts tools dangerous -type f -name '*.sh' -o -type f -name 'b13-*' -print0)
exit "$fail"
