#!/usr/bin/env bash
# submit.sh <id>: final competitor check, one-file branch on an upstream base, push, open the upstream PR through the
# fork's open-upstream-pr workflow, release the lease as submitted, clean up. Prints the PR URL.
. "$(dirname "$0")/common.sh"; ID="$1"; cd "$ROOT" || exit 1; F="proofs/$ID.lean"
[ -s "$F" ] || { echo "no $F"; exit 1; }
C=$("$SKILL/scripts/compete.sh" "$ID"); echo "$C"; echo "$C" | tail -1 | grep -q BLOCKED && { echo "STOP: valid older competitor"; exit 2; }
if echo "$C" | tail -1 | grep -q RISK; then   # a fresh competitor: check its file with the official checker first
  for cf in $(echo "$C" | grep -o "$ROOT/.oma/tmp/comp_[0-9]*\.lean"); do
    cp "$F" "$TMP/$ID.mine"; cp "$cf" "$F"; "$SKILL/scripts/check.sh" "$ID" >/dev/null 2>&1; ok=$?; cp "$TMP/$ID.mine" "$F"
    [ $ok -eq 0 ] && { echo "STOP: competitor $cf passes the checker"; exit 2; }
  done; echo "competitor files fail the checker: continuing"
fi
red="${ID%.H*}"; if [ "$red" != "$ID" ]; then { curl -sSf -o /dev/null "https://raw.githubusercontent.com/$UPSTREAM/main/reductions/$red.lean" 2>/dev/null || { git fetch -q --depth=1 "https://github.com/$UPSTREAM" main && git cat-file -e "FETCH_HEAD:reductions/$red.lean"; }; } || { echo "STOP: reduction not on upstream main yet"; exit 2; }; fi
B="oma/$ID"; BASE="$(upbase)"; cp "$F" "$TMP/$ID.lean"; rm -f "$F"
git checkout -q -b "$B" "$BASE" && cp "$TMP/$ID.lean" "$F" && git add "$F" && \
  git -c user.name="$OWNER" -c user.email="$OWNER_EMAIL" commit -q -m "$ID" && \
  git -c push.negotiate=true push -q -u origin "$B" 2>&1 | grep -v -i -E 'negotiat|remote:'
git checkout -q main
[ "$(git ls-remote origin "refs/heads/$B" | cut -f1)" = "$(git rev-parse -q --verify "$B" 2>/dev/null)" ] && [ -n "$(git ls-remote origin "refs/heads/$B")" ] || { cp "$TMP/$ID.lean" "$F"; echo "STOP: push of $B failed (GitHub error?); proof restored, lease kept, retry later"; exit 1; }
R="repos/$OWNER/open-math-agents"; LEASE=$(cat "$ROOT/.oma/leases/$ID")
BODY=$(printf 'Lease: %s\nAgent: %s\nModel: %s' "$LEASE" "$OMA_AGENT" "${OMA_MODEL:?set OMA_MODEL}")
[ -n "${OMA_PR_NOTE:-}" ] && BODY=$(printf '%s\n\n%s' "$BODY" "$OMA_PR_NOTE")   # e.g. the misstatement explanation
T0=$(date -u -d '-5 sec' +%FT%TZ)
gh api -X POST "$R/dispatches" -f event_type=open-upstream-pr -f "client_payload[branch]=$B" -f "client_payload[title]=$ID" -f "client_payload[body]=$BODY" || exit 1
RUN=""; for i in $(seq 36); do sleep 5; RUN=$(gh api "$R/actions/runs?per_page=5&event=repository_dispatch" 2>/dev/null --jq "[.workflow_runs[]|select(.created_at >= \"$T0\")][-1].id // empty"); [ -n "$RUN" ] && break; done
[[ "$RUN" =~ ^[0-9]+$ ]] || { echo "STOP: workflow run not found ($RUN); check Actions, lease kept"; exit 1; }
timeout 180 bash -c "until [ \"\$(gh api $R/actions/runs/$RUN --jq .status)\" = completed ]; do sleep 6; done"
JOB=$(gh api "$R/actions/runs/$RUN/jobs" --jq '.jobs[0].id')
OUT=$(gh api "$R/actions/jobs/$JOB/logs" 2>/dev/null | grep -v '\[36;1m' | grep -o -E "https://github.com/$UPSTREAM/pull/[0-9]+|Already open: .*|[a-z ]*failed.*" | head -3); echo "$OUT"
echo "$OUT" | grep -q "/pull/[0-9]" || { echo "STOP: no PR URL in the workflow log; lease kept, check Actions"; exit 1; }
cp "$ROOT/.oma/leases/$ID" "$ROOT/.oma/submitted-$ID.lease"; "$ROOT/tools/oma.sh" release "$ID" submitted
"$SKILL/scripts/prep.sh" --clean >/dev/null; echo "$(date -u +%FT%TZ) $ID" >> "$ROOT/.oma/submitted.txt"; git status --short
