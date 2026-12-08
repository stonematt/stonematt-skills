#!/usr/bin/env bash
# strip-preamble.sh <input-file> <subagent-output-file>
# Keep from the first line containing the input's first line; drop agentId harness lines. Prints result.
set -euo pipefail
[[ $# -eq 2 && -f "$1" && -f "$2" ]] || { echo "usage: strip-preamble.sh <input-file> <subagent-output-file>" >&2; exit 2; }
FIRST=$(head -n 1 "$1")
awk -v h="$FIRST" 'index($0,h){found=1} found' "$2" | sed '/^agentId: [a-f0-9]* (use SendMessage/d'
