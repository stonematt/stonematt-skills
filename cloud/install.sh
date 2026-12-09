#!/usr/bin/env bash
# Install the user-scope Claude Code setup into a Claude Code on the web container.
#
# The cloud environment's setup script clones this repo at `dev` and runs this
# file. It copies, flat into ~/.claude/skills:
#   - Matt Pocock's skills (engineering + productivity), pinned to POCOCK_REF,
#     without `code-review`, which would shadow the bundled /code-review;
#   - this pack's skills, every bucket, from the checkout this script runs in;
# then installs cloud/user-CLAUDE.md as ~/.claude/CLAUDE.md.
#
# Fail-open: a setup script that exits non-zero stops the session from starting,
# so every step tolerates a network failure and the script always exits 0.
#
# Run: bash cloud/install.sh [--dest <claude-dir>]   (default: $HOME/.claude)

set -u

POCOCK_REPO=https://github.com/mattpocock/skills.git
POCOCK_REF=1fffdf0c54d934d4cde43044cdf7477ec5284dfd

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dest="$HOME/.claude"
[ "${1:-}" = "--dest" ] && [ -n "${2:-}" ] && dest="$2"
skills="$dest/skills"
mkdir -p "$skills"

copy_skill() {
  local name
  name="$(basename "$1")"
  rm -rf "${skills:?}/$name" && cp -r "$1" "$skills/$name"
}

pocock="$(mktemp -d)"
if git clone -q "$POCOCK_REPO" "$pocock" && git -C "$pocock" checkout -q "$POCOCK_REF"; then
  for d in "$pocock"/skills/engineering/*/ "$pocock"/skills/productivity/*/; do
    [ -f "$d/SKILL.md" ] || continue
    [ "$(basename "$d")" = code-review ] && continue
    copy_skill "$d"
  done
else
  echo "cloud/install.sh: Pocock skills skipped (clone or checkout failed)" >&2
fi
rm -rf "$pocock"

# This pack installs second, so a name clash resolves to the stone skill.
for d in "$repo"/skills/*/*/; do
  [ -f "$d/SKILL.md" ] || continue
  [ "$(basename "$(dirname "$d")")" = deprecated ] && continue
  copy_skill "$d"
done

cp "$repo/cloud/user-CLAUDE.md" "$dest/CLAUDE.md"
exit 0
