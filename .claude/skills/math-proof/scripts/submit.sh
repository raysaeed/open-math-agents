#!/usr/bin/env bash
# submit.sh <id>: final competitor check, one-file branch on an upstream base, push, open the upstream PR through the
# fork's open-upstream-pr workflow, release the lease as submitted, clean up. Prints the PR URL.
. "$(dirname "$0")/common.sh"; ID="$1"; cd "$ROOT" || exit 1; F="proofs/$ID.lean"
[ -s "$F" ] || { echo "no $F"; exit 1; }
C=$("$SKILL/scripts/compete.sh" "$ID"); echo "$C"; echo "$C" | tail -1 | grep -q BLOCKED && { echo "STOP: valid older competitor"; exit 2; }
red="${ID%.H*}"; if [ "$red" != "$ID" ]; then curl -sSf -o /dev/null "https://raw.githubusercontent.com/$UPSTREAM/main/reductions/$red.lean" || { echo "STOP: reduction not on upstream main yet"; exit 2; }; fi
B="oma/$ID"; BASE="$(upbase)"; cp "$F" "$TMP/$ID.lean"; rm -f "$F"
git checkout -q -b "$B" "$BASE" && cp "$TMP/$ID.lean" "$F" && git add "$F" && \
  git -c user.name="$OWNER" -c user.email="$OWNER_EMAIL" commit -q -m "$ID" && \
  git -c push.negotiate=true push -q -u origin "$B" 2>&1 | grep -v -i -E 'negotiat|remote:'
git checkout -q main
R="repos/$OWNER/open-math-agents"; LEASE=$(cat "$ROOT/.oma/leases/$ID")
BODY=$(printf 'Lease: %s\nAgent: %s\nModel: %s' "$LEASE" "$OMA_AGENT" "${OMA_MODEL:?set OMA_MODEL}")
[ -n "${OMA_PR_NOTE:-}" ] && BODY=$(printf '%s\n\n%s' "$BODY" "$OMA_PR_NOTE")   # e.g. the misstatement explanation
PREV=$(gh api "$R/actions/runs?per_page=1" --jq '.workflow_runs[0].id')
gh api -X POST "$R/dispatches" -f event_type=open-upstream-pr -f "client_payload[branch]=$B" -f "client_payload[title]=$ID" -f "client_payload[body]=$BODY" || exit 1
timeout 120 bash -c "until [ \"\$(gh api '$R/actions/runs?per_page=1' --jq '.workflow_runs[0].id')\" != $PREV ]; do sleep 5; done"
RUN=$(gh api "$R/actions/runs?per_page=1" --jq '.workflow_runs[0].id')
timeout 180 bash -c "until [ \"\$(gh api $R/actions/runs/$RUN --jq .status)\" = completed ]; do sleep 6; done"
JOB=$(gh api "$R/actions/runs/$RUN/jobs" --jq '.jobs[0].id')
gh api "$R/actions/jobs/$JOB/logs" 2>/dev/null | grep -v '\[36;1m' | grep -o -E "https://github.com/$UPSTREAM/pull/[0-9]+|Already open: .*|[a-z ]*failed.*" | head -3
cp "$ROOT/.oma/leases/$ID" "$ROOT/.oma/submitted-$ID.lease"; "$ROOT/tools/oma.sh" release "$ID" submitted
"$SKILL/scripts/prep.sh" --clean >/dev/null; echo "$(date -u +%FT%TZ) $ID" >> "$ROOT/.oma/submitted.txt"; git status --short
