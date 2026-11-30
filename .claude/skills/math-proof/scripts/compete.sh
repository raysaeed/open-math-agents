#!/usr/bin/env bash
# compete.sh <id>: is there an older VALID competing proof? Last line: CLEAR / BLOCKED / RISK.
. "$(dirname "$0")/common.sh"; ID="$1"; PF="$TMP/prfetch"
mkdir -p "$PF"; ( cd "$PF"; [ -d .git ] || git init -q; git remote add up "https://github.com/$UPSTREAM" 2>/dev/null )
PRS=$(curl -sS -m 30 -G https://api.github.com/search/issues --data-urlencode "q=repo:$UPSTREAM is:pr is:open in:title \"$ID\"" | python3 -I -c '
import json,sys;d=json.load(sys.stdin);k,me=sys.argv[1],sys.argv[2]
for i in d.get("items",[]):
  if i["title"].split()[0].rstrip(":")==k and i["user"]["login"]!=me: print(i["number"],i["user"]["login"],i["comments"])' "$ID" "$OWNER")
[ -z "$PRS" ] && { echo "CLEAR: no open competing PR"; exit 0; }
worst=CLEAR
while read pr user ncom; do
  st=$(for v in "" "&view=open-rejections"; do url="https://lefttosolve.com/api/pending?handle=$user$v"
    for page in 1 2 3 4; do r=$(curl -sS -m 30 "$url"); echo "$r" | python3 -I -c '
import json,sys;d=json.load(sys.stdin)
for s in d.get("submissions",[]):
  if s.get("pr")==int(sys.argv[1]): print(s.get("state"))' "$pr"
      n=$(echo "$r" | python3 -I -c 'import json,sys;print(json.load(sys.stdin).get("next") or "")'); [ -z "$n" ] && break; url="https://lefttosolve.com$n"; done; done | head -1)
  case "$st" in
    rejected) echo "  #$pr @$user: rejected -> dead";;
    verdict|checking|queued|sent|merging) echo "  #$pr @$user: $st (passed or in checking) -> VALID competitor"; worst=BLOCKED;;
    *) ( cd "$PF"; timeout 120 git fetch -q --depth=1 --filter=blob:none up pull/$pr/head 2>/dev/null; git show FETCH_HEAD:proofs/$ID.lean ) > "$TMP/comp_$pr.lean" 2>/dev/null
       age=$(curl -sS -m 30 -G https://api.github.com/search/issues --data-urlencode "q=repo:$UPSTREAM is:pr $pr" | python3 -I -c 'import json,sys,datetime as dt;d=json.load(sys.stdin);it=[i for i in d.get("items",[]) if i["number"]==int(sys.argv[1])];print(int((dt.datetime.now(dt.UTC)-dt.datetime.fromisoformat(it[0]["created_at"].replace("Z","+00:00"))).total_seconds()//60) if it else 9999)' "$pr")
       if [ -s "$TMP/comp_$pr.lean" ] && [ "$ncom" = 0 ] && [ "${age:-0}" -ge 120 ]; then echo "  #$pr @$user: ${age} min old, no rejection comment + proof file -> most likely passed, waiting to merge"; worst=BLOCKED
       elif [ -s "$TMP/comp_$pr.lean" ] && [ "$ncom" = 0 ]; then echo "  #$pr @$user: only ${age} min old (not checked yet?); file at $TMP/comp_$pr.lean -> run a local check on it"; [ $worst = CLEAR ] && worst=RISK
       elif [ -s "$TMP/comp_$pr.lean" ]; then echo "  #$pr @$user: $ncom comment(s), state unknown; file at $TMP/comp_$pr.lean (run a local check on it)"; [ $worst = CLEAR ] && worst=RISK
       else echo "  #$pr @$user: unknown to site; no proof file -> likely not a proof"; fi;;
  esac
done <<< "$PRS"
echo "$worst"
