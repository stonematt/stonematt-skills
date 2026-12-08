#!/usr/bin/env bash
# validate.sh <input-file> <annotated-file>
# Exit 0 pass; 1 fail, retry allowed (input <= CEILING_BYTES); 2 fail, no retry. Reason on stderr.
set -uo pipefail
[[ $# -eq 2 && -f "$1" && -f "$2" ]] || { echo "usage: validate.sh <input-file> <annotated-file>" >&2; exit 2; }
IN=$1; OUT=$2
CEILING_BYTES="${CEILING_BYTES:-8192}"
IN_BYTES=$(wc -c < "$IN" | tr -d ' ')
OUT_BYTES=$(wc -c < "$OUT" | tr -d ' ')
IN_LINES=$(wc -l < "$IN" | tr -d ' ')
OUT_LINES=$(wc -l < "$OUT" | tr -d ' ')
OPEN=$(grep -o '\[\[' "$OUT" | wc -l | tr -d ' ')
CLOSE=$(grep -o '\]\]' "$OUT" | wc -l | tr -d ' ')
FAIL=0
if (( OUT_BYTES > IN_BYTES * 130 / 100 )); then
  echo "[annotate-wikilinks] FAIL: output $OUT_BYTES > input $IN_BYTES x 1.30 (likely duplicated body)" >&2; FAIL=1
fi
if (( OUT_LINES < IN_LINES )); then
  echo "[annotate-wikilinks] FAIL: dropped lines ($OUT_LINES < $IN_LINES)" >&2; FAIL=1
fi
if (( OPEN != CLOSE )); then
  echo "[annotate-wikilinks] FAIL: unbalanced wikilinks ($OPEN open, $CLOSE close)" >&2; FAIL=1
fi
(( FAIL == 0 )) && exit 0
if (( IN_BYTES > CEILING_BYTES )); then
  echo "[annotate-wikilinks] input ${IN_BYTES}B above ceiling ${CEILING_BYTES}B: NOT retrying (would double the LLM re-emit). Annotate a summary, not raw." >&2
  exit 2
fi
exit 1
