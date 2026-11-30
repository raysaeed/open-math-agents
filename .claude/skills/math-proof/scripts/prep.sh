#!/usr/bin/env bash
# prep.sh <step-id>: fetch the reduction chain + root statement from upstream main, adding ONLY files missing locally.
# prep.sh --clean removes exactly what it added (recorded in .oma/added.txt).
. "$(dirname "$0")/common.sh"; set -euo pipefail; cd "$ROOT"; LOG=.oma/added.txt
if [ "${1:-}" = "--clean" ]; then [ -f $LOG ] && while read f; do rm -f "$f"; done < $LOG; rm -f $LOG; git status --short; exit 0; fi
ID="$1"; RAW="https://raw.githubusercontent.com/$UPSTREAM/main"
add() { local f="$1"; if git ls-files --error-unmatch "$f" >/dev/null 2>&1 || [ -f "$f" ]; then return 0; fi
  for try in 1 2 3; do
    if curl -sSf -m 30 "$RAW/$f" -o "$f" 2>/dev/null; then echo "$f" >> $LOG; echo "added $f"; return 0; fi
    rm -f "$f"; sleep 2
  done
  # raw.githubusercontent rate-limits (429): fall back to a shallow fetch of upstream main
  if [ -z "${UPFETCHED:-}" ]; then git fetch -q --depth=1 "https://github.com/$UPSTREAM" main && UPFETCHED=$(git rev-parse FETCH_HEAD); fi
  if [ -n "${UPFETCHED:-}" ] && git show "$UPFETCHED:$f" > "$f" 2>/dev/null; then echo "$f" >> $LOG; echo "added $f (git)"; return 0; fi
  rm -f "$f"
  echo "WARNING: could not fetch $f from upstream main (not merged yet, or network); the check will fail" >&2; }
cur="$ID"
while [[ "$cur" =~ ^(.*)\.H[0-9]+$ ]]; do red="${BASH_REMATCH[1]}"; add "reductions/$red.lean"; cur="${red%.R*}"; done
add "statements/$cur.lean"
