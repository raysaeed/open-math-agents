#!/usr/bin/env bash
# Shared settings for the math-proof skill scripts. Source it: . "$(dirname "$0")/common.sh"
ROOT="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
export PATH="$HOME/.elan/bin:/root/.elan/bin:$PATH"
export OMA_AGENT="${OMA_AGENT:-claude-code}"
SKILL="$ROOT/.claude/skills/math-proof"
TMP="$ROOT/.oma/tmp"; mkdir -p "$TMP" "$ROOT/.oma/leases"
UPSTREAM=lefttosolve2/open-math-agents
OWNER="${OMA_OWNER:-$(gh api user --jq .login 2>/dev/null)}"
OWNER_EMAIL="${OMA_EMAIL:-$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"' 2>/dev/null)}"
# An upstream commit already in this clone, to base one-file proof branches on: the newest commit on main that is
# not a "Fork only:" commit (the fork's main carries fork-only commits on top of an upstream snapshot).
upbase() {
  local b; b="$(git -C "$ROOT" log --format=%H --invert-grep --grep='^Fork only' -1 origin/main 2>/dev/null)"
  if [ -z "$b" ]; then git -C "$ROOT" fetch -q --deepen 20 origin main; b="$(git -C "$ROOT" log --format=%H --invert-grep --grep='^Fork only' -1 origin/main)"; fi
  echo "$b"
}
