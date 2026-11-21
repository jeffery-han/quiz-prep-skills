#!/bin/sh
# Run every answer-key checker (*-check.py, *-check.mjs) under a folder, each from its own directory.
# Usage:  sh run-checkers.sh <course-or-quizzes-dir>     Exit status is non-zero if any checker fails.
root=${1:-.}
fail=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  case "$f" in *.py) run=python3 ;; *.mjs) run=node ;; esac
  if (cd "$(dirname "$f")" && "$run" "$(basename "$f")" >/dev/null 2>&1); then
    echo "ok    $f"
  else
    echo "FAIL  $f"; fail=1
  fi
done <<EOF2
$(find "$root" \( -name '*-check.py' -o -name '*-check.mjs' \) -not -path '*/templates/*' | sort)
EOF2
exit $fail
