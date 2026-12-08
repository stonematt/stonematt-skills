#!/usr/bin/env bash
# prepare-vocab.sh — build/refresh a vault's vocab cache, optionally pre-filter it against doc text.
#
# Usage:
#   prepare-vocab.sh [--vault NAME] [--refresh] [--ttl HOURS] [--text FILE]
#
# --vault    Obsidian vault name. Falls back to $OBSIDIAN_VAULT. No other default:
#            with neither set, exits 2 so the caller asks the user.
# --refresh  Force rebuild even if the cache is fresh
# --ttl      Cache validity in hours (default: 24)
# --text     Path to a markdown/text file. Pre-filter vocab to entries whose
#            canonical or alias matches the text (case-insensitive, whole-word).
#
# Without --text: emit the full vocab JSON to stdout.
#
# Data dir (cache, config, exclusions override): $ANNOTATE_WIKILINKS_DIR, relative
# to the vault root. No default. When it is unset, the script lists candidate
# folders from the vault's config folders and exits 3, so the caller confirms one
# with the user and records it (see "First run" in SKILL.md).
#
# Config: <data dir>/config.json, optional. Each top-level key replaces the
# default of the same name. See the "Configure for your vault" section of SKILL.md.
#
# Requires: the `obsidian` CLI (Obsidian running), python3.
set -euo pipefail

VAULT="${OBSIDIAN_VAULT:-}"
REFRESH=0
TTL_HOURS=24
TEXT_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --vault)   VAULT="$2"; shift 2 ;;
    --refresh) REFRESH=1; shift ;;
    --ttl)     TTL_HOURS="$2"; shift 2 ;;
    --text)    TEXT_FILE="$2"; shift 2 ;;
    *) echo "unknown flag: $1" >&2; exit 2 ;;
  esac
done

[[ -n "$VAULT" ]] || { echo "missing --vault (or OBSIDIAN_VAULT); ask the user which vault" >&2; exit 2; }

VAULT_ROOT=$(obsidian vault="$VAULT" eval code="this.app.vault.adapter.basePath" 2>&1 | sed -n 's/^=> //p' | head -1)
if [[ -z "$VAULT_ROOT" || ! -d "$VAULT_ROOT" ]]; then
  echo "could not resolve vault '$VAULT'" >&2; exit 1
fi

if [[ -z "${ANNOTATE_WIKILINKS_DIR:-}" ]]; then
  # Suggest <config folder>/agents/annotate-wikilinks when the vault has an agents
  # folder there, else <config folder>/annotate-wikilinks.
  echo "ANNOTATE_WIKILINKS_DIR is not set; confirm a data dir with the user" >&2
  found=0
  while IFS= read -r d; do
    name=${d##*/}
    if [[ -d "$d/agents" ]]; then echo "candidate: $name/agents/annotate-wikilinks"
    else echo "candidate: $name/annotate-wikilinks"; fi
    found=1
  done < <(find "$VAULT_ROOT" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | grep -iE '/[^/]*(config|conf|settings|meta|system)[^/]*$' | sort)
  [[ $found -eq 1 ]] || echo "candidate: none (no config folder found at the vault root)"
  exit 3
fi

DATA_DIR="$VAULT_ROOT/$ANNOTATE_WIKILINKS_DIR"
CACHE_FILE="$DATA_DIR/vocab.json"
CONFIG_FILE="$DATA_DIR/config.json"
mkdir -p "$DATA_DIR"

# Merge config.json over the defaults. Emits one line of JSON for the JS below.
CFG=$(python3 - "$CONFIG_FILE" <<'PY'
import json, os, sys
cfg = {
    # Frontmatter keys that hold a note's type, checked in order.
    "type_keys": ["fileClass", "type"],
    # Type values (case-insensitive) that make a note a person, org or project.
    "types": {
        "person": ["person", "people"],
        "org": ["org", "organization", "company"],
        "project": ["project"],
    },
    # Tags (without #, case-insensitive; a nested tag matches on its last part).
    "type_tags": {
        "person": ["person", "people"],
        "org": ["org", "organization", "company"],
        "project": ["project"],
    },
    # Folders (vault-relative prefixes) whose notes are that type.
    "type_folders": {"person": [], "org": [], "project": []},
    # Notes in a folder with one of these names, or with one of these basenames, are skipped.
    "skip_folders": ["templates", "Templates", "_templates"],
    "skip_notes": [],
    # Frontmatter fields (case-insensitive) whose wikilinks name a note's orgs.
    "org_link_fields": ["organization", "org", "company", "affiliation", "links", "area"],
    # A folder whose direct subfolders become linkable "area" entries. null = off.
    "areas_folder": None,
    # Area names that are never linked (common words).
    "area_stoplist": ["work", "home", "personal", "professional", "finance", "food",
                      "career", "cars", "trip", "travel", "health", "coaching", "investing"],
    # Add a first-name alias to a person with no aliases ("Jane Doe" -> "Jane").
    "first_name_alias": True,
}
path = sys.argv[1]
if os.path.isfile(path):
    try:
        user = json.load(open(path))
    except json.JSONDecodeError as e:
        sys.exit(f"bad JSON in {path}: {e}")
    cfg.update(user)
print(json.dumps(cfg))
PY
)

needs_rebuild() {
  [[ "$REFRESH" == 1 ]] && return 0
  [[ ! -s "$CACHE_FILE" ]] && return 0
  [[ -f "$CONFIG_FILE" && "$CONFIG_FILE" -nt "$CACHE_FILE" ]] && return 0
  local age_sec
  age_sec=$(( $(date +%s) - $(stat -f %m "$CACHE_FILE" 2>/dev/null || stat -c %Y "$CACHE_FILE") ))
  [[ $age_sec -gt $(( TTL_HOURS * 3600 )) ]]
}

if needs_rebuild; then
  echo "[prepare-vocab] building vocab cache..." >&2

  JS_BODY='
    const lc = s => String(s).toLowerCase();
    const lcList = a => (a || []).map(lc);
    const TYPES = ["person", "org", "project"];
    const fmGet = (fm, key) => {
      const k = Object.keys(fm).find(x => lc(x) === lc(key));
      return k === undefined ? undefined : fm[k];
    };
    const asArr = v => Array.isArray(v) ? v : (v == null ? [] : [v]);
    const skipFolders = new Set(CFG.skip_folders || []);
    const skipNotes = new Set(CFG.skip_notes || []);

    function noteTags(c) {
      const tags = new Set();
      for (const t of c.tags || []) tags.add(t.tag.replace(/^#/, ""));
      for (const t of asArr(c.frontmatter && fmGet(c.frontmatter, "tags")))
        if (typeof t === "string") tags.add(t.replace(/^#/, ""));
      return [...tags];
    }

    function typeOf(f, c) {
      const fm = (c && c.frontmatter) || {};
      for (const key of CFG.type_keys || []) {
        for (const v of asArr(fmGet(fm, key))) {
          if (typeof v !== "string") continue;
          for (const t of TYPES) if (lcList((CFG.types || {})[t]).includes(lc(v))) return t;
        }
      }
      const tagLeaves = c ? noteTags(c).map(t => lc(t.split("/").pop())) : [];
      for (const t of TYPES) {
        const want = lcList((CFG.type_tags || {})[t]);
        if (tagLeaves.some(x => want.includes(x))) return t;
      }
      for (const t of TYPES) {
        for (const dir of (CFG.type_folders || {})[t] || []) {
          const d = dir.replace(/\/+$/, "") + "/";
          if (f.path.startsWith(d)) return t;
        }
      }
      return null;
    }

    const files = app.vault.getMarkdownFiles();
    const typed = [];
    for (const f of files) {
      if (skipNotes.has(f.basename)) continue;
      if (f.path.split("/").slice(0, -1).some(p => skipFolders.has(p))) continue;
      const c = app.metadataCache.getFileCache(f);
      const t = typeOf(f, c);
      if (t) typed.push({f, c: c || {}, t});
    }
    const typeByPath = new Map(typed.map(x => [x.f.path, x.t]));
    const isOrg = target => target && typeByPath.get(target.path) === "org";

    const entries = [];
    for (const {f, c, t} of typed) {
      const fm = c.frontmatter || {};
      const aliases = [];
      for (const a of asArr(fmGet(fm, "aliases"))) if (typeof a === "string" && a.trim()) aliases.push(a.trim());

      if (t === "person" && CFG.first_name_alias && aliases.length === 0) {
        const parts = f.basename.split(/\s+/);
        if (parts.length > 1 && /^[A-Z][a-z]+$/.test(parts[0])) aliases.push(parts[0]);
      }

      const orgs = new Set();
      for (const key of CFG.org_link_fields || []) {
        for (const item of asArr(fmGet(fm, key))) {
          if (typeof item !== "string") continue;
          const m = item.match(/\[\[([^\]|]+)/);
          const name = (m ? m[1] : item).trim().split("#")[0];
          if (!name) continue;
          const target = app.metadataCache.getFirstLinkpathDest(name, f.path);
          if (isOrg(target)) orgs.add(target.basename);
        }
      }
      for (const l of c.links || []) {
        const target = app.metadataCache.getFirstLinkpathDest(l.link.split("#")[0].split("|")[0], f.path);
        if (isOrg(target)) orgs.add(target.basename);
      }

      entries.push({canonical: f.basename, aliases, fileClass: t, orgs: [...orgs], tags: noteTags(c)});
    }

    // Areas: each direct subfolder of areas_folder is a linkable entry named
    // after the folder. It resolves to a same-named note when one exists,
    // else renders as a ghost link.
    if (CFG.areas_folder) {
      const areaRoot = app.vault.getAbstractFileByPath(CFG.areas_folder.replace(/\/+$/, ""));
      const names = areaRoot && areaRoot.children ? areaRoot.children.filter(x => x.children).map(x => x.name) : [];
      const seen = new Set(entries.map(e => e.canonical));
      for (const name of names) {
        if (seen.has(name)) continue;
        entries.push({canonical: name, aliases: [], fileClass: "area", orgs: [], tags: []});
        seen.add(name);
      }
    }

    // Projects are kept for disambiguation only, never as first-mention link targets.
    for (const e of entries) if (e.fileClass === "project") e.disambiguation_only = true;

    // Tag-based org inference: a tag that matches an org name (no spaces),
    // its initials, or an alias adds that org. "#acmecorp" or "#ac" -> "Acme Corp".
    const orgIndex = new Map();
    for (const e of entries.filter(x => x.fileClass === "org")) {
      orgIndex.set(lc(e.canonical).replace(/\s+/g, ""), e.canonical);
      const initials = lc(e.canonical.split(/\s+/).map(w => w[0]).join(""));
      if (initials.length >= 2) orgIndex.set(initials, e.canonical);
      for (const a of e.aliases) orgIndex.set(lc(a).replace(/\s+/g, ""), e.canonical);
    }
    for (const e of entries.filter(x => x.fileClass !== "org")) {
      for (const t of e.tags) {
        const key = lc(t).replace(/[\/_\-\s]+/g, "");
        if (orgIndex.has(key) && !e.orgs.includes(orgIndex.get(key))) e.orgs.push(orgIndex.get(key));
      }
    }

    return JSON.stringify({built_at: new Date().toISOString(), count: entries.length, entries});
  '
  JS="(async()=>{ const CFG = ${CFG}; ${JS_BODY} })()"

  RAW=$(obsidian vault="$VAULT" eval code="$JS" 2>&1 | sed -n 's/^=> //p')
  if [[ -z "$RAW" ]]; then
    echo "vocab build returned empty (obsidian eval failed silently)" >&2
    exit 1
  fi
  printf '%s' "$RAW" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(json.dumps(d,indent=2))' > "$CACHE_FILE"
  COUNT=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("count","?"))' "$CACHE_FILE" 2>/dev/null || echo "?")
  echo "[prepare-vocab] wrote $CACHE_FILE ($COUNT entries)" >&2
fi

# emit (filtered or full)
if [[ -n "$TEXT_FILE" ]]; then
  if [[ ! -f "$TEXT_FILE" ]]; then
    echo "no such text file: $TEXT_FILE" >&2; exit 1
  fi
  python3 - "$CACHE_FILE" "$TEXT_FILE" "$CFG" <<'PY'
import json, re, sys
cache = json.load(open(sys.argv[1]))
raw_text = open(sys.argv[2]).read()
cfg = json.loads(sys.argv[3])
text = raw_text.lower()
entries = cache.get("entries", [])

# Area names are folder names, which are often common words.
# Names in area_stoplist never match. Any other all-lowercase area name
# matches only its Capitalized form (case-sensitive), so "Kestrel" links
# but "kestrel" in running prose does not.
AREA_STOPLIST = {s.lower() for s in cfg.get("area_stoplist", [])}

def hit(name: str) -> bool:
    name = name.strip()
    if not name:
        return False
    return re.search(r"\b" + re.escape(name.lower()) + r"\b", text) is not None

def area_hit(name: str) -> bool:
    name = name.strip()
    if not name or name.lower() in AREA_STOPLIST:
        return False
    if name == name.lower():
        cap = name[0].upper() + name[1:]
        return re.search(r"\b" + re.escape(cap) + r"\b", raw_text) is not None
    return hit(name)

filtered = []
for e in entries:
    names = [e["canonical"]] + e.get("aliases", [])
    match = area_hit if e.get("fileClass") == "area" else hit
    if any(match(n) for n in names):
        filtered.append(e)

print(json.dumps({"built_at": cache.get("built_at"), "count": len(filtered), "entries": filtered}, indent=2))
PY
else
  cat "$CACHE_FILE"
fi
