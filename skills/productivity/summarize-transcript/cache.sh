#!/usr/bin/env bash
# cache.sh — summary cache for summarize-transcript.
#   cache.sh key <transcript> <template>   print <sha>_<sha>
#   cache.sh get <key>                     print cached summary, exit 0; exit 1 on miss (runs 14-day GC)
#   cache.sh put <key> <file>              clean file, write cache, print cache path
set -euo pipefail
ROOT="${XDG_CACHE_HOME:-$HOME/.cache}/summarize-transcript"

sha() { shasum -a 256 "$1" | cut -d' ' -f1; }

case "${1:-}" in
  key)
    [[ -f "${2:-}" && -f "${3:-}" ]] || { echo "usage: cache.sh key <transcript> <template>" >&2; exit 2; }
    printf '%s_%s\n' "$(sha "$2")" "$(sha "$3")"
    ;;
  get)
    KEY="${2:-}"; [[ -n "$KEY" ]] || { echo "usage: cache.sh get <key>" >&2; exit 2; }
    mkdir -p "$ROOT"
    find "$ROOT" -mindepth 1 -maxdepth 1 -type d -mtime +14 -exec rm -rf {} \; 2>/dev/null || true
    F="$ROOT/$KEY/summary.md"
    if [[ -s "$F" ]]; then
      touch "$ROOT/$KEY" "$F"
      cat "$F"
      echo "[summarize-transcript] cache hit: $F" >&2
      exit 0
    fi
    exit 1
    ;;
  put)
    KEY="${2:-}"; IN="${3:-}"
    [[ -n "$KEY" && -f "$IN" ]] || { echo "usage: cache.sh put <key> <file>" >&2; exit 2; }
    CLEAN=$(awk '/^## / || /^# Summary/ {found=1} found' "$IN" | sed '/^agentId: [a-f0-9]* (use SendMessage/d')
    if [[ -z "${CLEAN//[$' \t\n']/}" ]]; then
      echo "summary empty or no recognizable heading; not caching" >&2; exit 1
    fi
    mkdir -p "$ROOT/$KEY"
    printf '%s\n' "$CLEAN" > "$ROOT/$KEY/summary.md"
    echo "$ROOT/$KEY/summary.md"
    ;;
  *) echo "usage: cache.sh {key|get|put} ..." >&2; exit 2 ;;
esac
