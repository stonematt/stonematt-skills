#!/usr/bin/env bash
# resolve-template.sh <genre> [vault] — print the template path: the vault's override, else the skill default.
#
# The vault is the second argument, else $OBSIDIAN_VAULT. With neither, or when the
# vault can't be reached, the skill default is used.
#
# A vault override lives at <override dir>/templates/<genre>.md. The override dir is
# a folder in the vault, found in this order:
#   1. $SUMMARIZE_TRANSCRIPT_DIR: an explicit path, relative to the vault root.
#   2. $SUMMARIZE_TRANSCRIPT_DIRS: a lookup map, "vault=path;vault=path". An entry
#      whose folder no longer exists is ignored with a warning.
#   3. Discovery: the one folder named summarize-transcript in the vault, outside
#      dot folders. Prints "record: <vault>=<path>" to stderr so the caller can add
#      it to the map.
# No folder means no overrides, which is normal.
set -euo pipefail
GENRE="${1:-}"; VAULT="${2:-${OBSIDIAN_VAULT:-}}"
[[ -n "$GENRE" ]] || { echo "usage: resolve-template.sh <genre> [vault]" >&2; exit 2; }
SKILL_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DEFAULT="$SKILL_DIR/templates/$GENRE.md"

override_dir() {
  local root="$1" pair found=()
  if [[ -n "${SUMMARIZE_TRANSCRIPT_DIR:-}" ]]; then echo "$SUMMARIZE_TRANSCRIPT_DIR"; return; fi
  if [[ -n "${SUMMARIZE_TRANSCRIPT_DIRS:-}" ]]; then
    IFS=';' read -ra pairs <<< "$SUMMARIZE_TRANSCRIPT_DIRS"
    for pair in "${pairs[@]}"; do
      [[ "${pair%%=*}" == "$VAULT" ]] || continue
      if [[ -d "$root/${pair#*=}" ]]; then echo "${pair#*=}"; return; fi
      echo "map entry $pair: folder missing; falling back to discovery" >&2
      break
    done
  fi
  while IFS= read -r d; do found+=("${d#"$root"/}"); done < <(
    find "$root" -mindepth 1 -name '.*' -prune -o -type d -name summarize-transcript -print | sort)
  if [[ ${#found[@]} -eq 1 ]]; then
    echo "record: $VAULT=${found[0]}" >&2
    echo "${found[0]}"
  elif [[ ${#found[@]} -gt 1 ]]; then
    echo "several summarize-transcript folders in vault '$VAULT' (${found[*]}); set SUMMARIZE_TRANSCRIPT_DIRS to pick one. Using the skill default." >&2
  fi
}

if [[ -n "$VAULT" ]] && command -v obsidian >/dev/null 2>&1; then
  ROOT=$(obsidian vault="$VAULT" eval code="this.app.vault.adapter.basePath" 2>&1 | sed -n 's/^=> //p' | head -1 || true)
  if [[ -n "$ROOT" && -d "$ROOT" ]]; then
    REL=$(override_dir "$ROOT")
    if [[ -n "$REL" ]]; then
      OV="$ROOT/$REL/templates/$GENRE.md"
      [[ -f "$OV" ]] && { echo "$OV"; exit 0; }
    fi
  fi
fi
if [[ -f "$SKILL_DEFAULT" ]]; then echo "$SKILL_DEFAULT"; exit 0; fi
echo "no template for genre $GENRE (available: $(ls "$SKILL_DIR/templates" | sed 's/\.md$//' | tr '\n' ' '))" >&2
exit 1
