#!/usr/bin/env bash
# leanfile.sh <id>: compile proofs/<id>.lean directly (faster iteration; the module must be built once by check.sh).
. "$(dirname "$0")/common.sh"; ID="$1"
( while true; do "$ROOT/tools/oma.sh" beat "$ID" >/dev/null 2>&1; sleep 400; done ) & BEAT=$!
cd "$ROOT/.oma/formal-conjectures"; S=$(date +%s)
timeout 1700 lake env lean "$ROOT/proofs/$ID.lean" > "$TMP/lean_out.txt" 2>&1; RC=$?; kill $BEAT 2>/dev/null
echo "exit $RC after $(( $(date +%s)-S ))s  (137 = killed for memory)"; grep -v -E 'linter|docstring|Note:|^\s*$' "$TMP/lean_out.txt" | head -40
