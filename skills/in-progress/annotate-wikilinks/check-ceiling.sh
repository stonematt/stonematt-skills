#!/usr/bin/env bash
# check-ceiling.sh — hard input-size ceiling for annotate-wikilinks.
#
# annotate-wikilinks re-emits its ENTIRE input through an LLM (Step 2). Above a
# few KB this hits a ~50% duplicate-body failure, and Step 4 validation RETRIES
# — doubling the wedge on exactly the inputs that already fail.
#
# This guard is the MANDATORY first preflight. Run it on the input BEFORE any
# vocab build or subagent dispatch. Above the ceiling it exits 1 with a loud
# message and the caller must annotate a SUMMARY, not the raw text.
#
# Usage:
#   check-ceiling.sh FILE
#   check-ceiling.sh --text "inline markdown"
#
# Env overrides (rarely needed):
#   CEILING_BYTES  (default 8192   = ~8 KB)
#   CEILING_WORDS  (default 1500)
#
# Exit codes:
#   0  input is within the ceiling — safe to annotate
#   1  input exceeds the ceiling — DO NOT annotate; summarize first
#   2  usage error
set -euo pipefail

CEILING_BYTES="${CEILING_BYTES:-8192}"
CEILING_WORDS="${CEILING_WORDS:-1500}"

if [[ $# -lt 1 ]]; then
  echo "usage: check-ceiling.sh FILE | --text \"...\"" >&2
  exit 2
fi

case "$1" in
  --text)
    [[ $# -ge 2 ]] || { echo "--text requires an argument" >&2; exit 2; }
    BYTES=$(printf '%s' "$2" | wc -c)
    WORDS=$(printf '%s' "$2" | wc -w)
    ;;
  *)
    [[ -f "$1" ]] || { echo "no such file: $1" >&2; exit 2; }
    BYTES=$(wc -c < "$1")
    WORDS=$(wc -w < "$1")
    ;;
esac

BYTES=$(( BYTES + 0 ))
WORDS=$(( WORDS + 0 ))
KB=$(( (BYTES + 512) / 1024 ))
CEIL_KB=$(( CEILING_BYTES / 1024 ))

if (( BYTES > CEILING_BYTES || WORDS > CEILING_WORDS )); then
  echo "[annotate-wikilinks] FAIL: input ${KB}KB / ${WORDS} words exceeds ceiling (${CEIL_KB}KB / ${CEILING_WORDS} words) — annotate a summary, not raw" >&2
  exit 1
fi

exit 0
