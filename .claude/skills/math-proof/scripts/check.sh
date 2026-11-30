#!/usr/bin/env bash
# check.sh <id>: exit 0 only if ACCEPTED (safe to chain: check.sh X && submit.sh X). The official check (exactly what CI runs), keeping the lease alive; prints VERDICT and error lines.
. "$(dirname "$0")/common.sh"; ID="$1"; cd "$ROOT" || exit 1
( while true; do "$ROOT/tools/oma.sh" beat "$ID" >/dev/null 2>&1; sleep 400; done ) & BEAT=$!
rm -f "$ROOT/.oma/verdict.json"; S=$(date +%s)
"$ROOT/tools/oma.sh" check "$ID" 2>&1 | grep -v -E 'linter|docstring|^$|Note:' | tail -4 | cut -c1-300
echo "took $(( $(date +%s)-S ))s"; kill $BEAT 2>/dev/null
python3 -I -c 'import json,re,sys;d=json.load(open(sys.argv[1]));print("VERDICT",d["verdict"],"|",d["reason"][:150]);print(sorted(set(re.findall(r"lean:(\d+):\d+: error: ([^\n]{0,90})",d["log"])))[:12]);sys.exit(0 if d["verdict"]=="accepted" else 1)' "$ROOT/.oma/verdict.json"
