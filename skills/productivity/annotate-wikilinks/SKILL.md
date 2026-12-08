---
name: annotate-wikilinks
description: Apply Kepano-style first-mention `[[wikilinks]]` to markdown text using an Obsidian vault's person/org/project vocabulary AND ghost-file links for proper nouns not yet in the vault. Reusable primitive — works on any markdown (transcripts, summaries, notes, drafts). Use when an orchestrator (a call or transcript processor, etc.) needs to wikilink-annotate a chunk of text, or when the user wants to first-mention-link a note they already have. Triggers on `/annotate-wikilinks`, "wikilink this", "first-mention link", "apply wikilinks to this transcript". Output is the annotated markdown.
---

# Annotate Wikilinks

Take a chunk of markdown text. Find first-mention occurrences of proper nouns. Wrap each first mention in `[[wikilinks]]`. Subsequent mentions stay plain. Skip excluded names.

**Ghost-file mode (default ON).** Proper nouns not in the vault vocabulary still get wikilinked using the surface form as canonical — Obsidian shows the link as unresolved until you create the note. Per Kepano: link liberally, let the graph grow.

Vocab matches use the vault's known canonical + aliases. Ghost-file matches use the surface form.

`<skill-dir>` below is the folder that holds this `SKILL.md`; the helper scripts live beside it.

## Requirements

- The [Obsidian CLI](https://help.obsidian.md/cli) (`obsidian`), with Obsidian running. The vocab build reads the vault through `obsidian eval`.
- `python3`.
- A way to run one isolated LLM pass (Step 2). In Claude Code, that is a subagent; elsewhere, do the pass inline.

## Contract

**Input:**
- `FILE` — markdown file to annotate. Or `--text "..."` for inline text.
- `--vault NAME` — Obsidian vault for vocab lookup. Falls back to `$OBSIDIAN_VAULT`. **No default:** if neither is set and the conversation does not make the vault clear, ask the user.
- `--no-ghosts` — disable ghost-file links (only annotate vocab matches). Default is ghost-on.
- `--run-id ID` — orchestrator-supplied run ID for pre-filter cache reuse across multiple calls in the same run.

**Data dir:** a folder named `annotate-wikilinks` inside the vault. It holds the vocab cache (`vocab.json`), the optional `config.json`, and the optional `exclusions.md` override. It lives in an ordinary folder, not a dot folder, so Obsidian Sync and git carry it with the vault, and each vault puts it where its own layout says. `prepare-vocab.sh` finds it in this order:

1. `$ANNOTATE_WIKILINKS_DIR`: an explicit override, relative to the vault root.
2. `$ANNOTATE_WIKILINKS_DIRS`: a lookup map in the `env` block of `~/.claude/settings.json`, `"vault=path;vault=path"`. A fast path only: an entry whose folder is gone is ignored.
3. Discovery: the one `annotate-wikilinks` folder in the vault, outside dot folders.

The vault is the source of truth. The map only saves the search. There is no default: on first run the skill proposes a folder (see **First run** in Step 0).

**Vocab categories (`fileClass` on each entry):**
- `person` — first-mention linkable
- `org` — first-mention linkable
- `area` — first-mention linkable, only when `areas_folder` is set (see below). Each direct subfolder of that folder becomes an entry named after the folder — **top-level only, no recursion**, so generic sub-folder names (`Meetings`, `Resources`) never become links. It resolves to a same-named note when one exists, else renders as a ghost link. **Common-word rule:** names in `area_stoplist` are never matched, and any other all-lowercase area name matches only its capitalized form ("Kestrel" yes, "kestrel" no).
- `project` — **disambiguation-only**. Entry carries `disambiguation_only: true`. The annotator MUST NOT promote project entries to first-mention wikilinks. Their `orgs` field is consulted only as a tiebreak signal when a person/org match is ambiguous. Projects accumulate stale and noisy names that would over-link mundane terms.

**Output:** annotated markdown to stdout.

## Configure for your vault

The skill finds people, orgs and projects in the vault by note type. With no config it recognizes a note as:

- **person** — frontmatter `fileClass` or `type` is `person`/`people`, or the note has tag `#person`/`#people`
- **org** — `fileClass`/`type` is `org`/`organization`/`company`, or the matching tag
- **project** — `fileClass`/`type` is `project`, or tag `#project`

Notes in a `templates` folder are skipped. Area linking is off. If no note matches, the vocab is empty and ghost-file mode still runs.

To match a different vault, write `<data dir>/config.json`. Each top-level key replaces its default; leave out what you don't need:

```json
{
  "type_keys": ["fileClass", "type"],
  "types": { "person": ["person"], "org": ["org", "company"], "project": ["project"] },
  "type_tags": { "person": ["person"], "org": ["org"], "project": ["project"] },
  "type_folders": { "person": ["People"], "org": ["Orgs"], "project": [] },
  "skip_folders": ["templates", "Templates", "_templates"],
  "skip_notes": ["Person Template"],
  "org_link_fields": ["organization", "org", "company", "affiliation", "links", "area"],
  "areas_folder": "Areas",
  "area_stoplist": ["work", "home", "personal", "finance"],
  "first_name_alias": true
}
```

- `type_folders`: every note under one of these vault-relative folders gets that type — the easy setup for a folder-per-type vault.
- `org_link_fields`: frontmatter fields (case-insensitive) whose wikilinks name a person's orgs. Body wikilinks to org notes count too.
- `first_name_alias`: a person with no `aliases` gets their first name as an alias ("Jane Doe" → "Jane").

A changed `config.json` triggers a rebuild on the next run.

## Rules

### Vocab matches
- **Skip `disambiguation_only` entries for first-mention linking.** Project entries are present in the filtered vocab only so their `orgs` can inform person/org disambiguation. Never wrap a project canonical or alias in `[[…]]`.
- **First-mention-per-doc.** Each canonical name gets ONE wikilink — the first occurrence. Subsequent mentions stay plain.
- **Case-insensitive whole-word.** "harbor food bank" and "Harbor Food Bank" both match canonical "Harbor Food Bank". Don't match inside other words ("Kestrelworks" must NOT match "Kestrel").
- **Plural / possessive.** `Kestrel's`, `Kestrels` count; trailing apostrophe-s or s stays OUTSIDE the wikilink: `[[Kestrel]]'s`.
- **Surface ≠ canonical:** use `[[canonical|surface]]`. Same: just `[[canonical]]`.
- **Prefer longer matches.** An excluded "Jane Doe" beats "Doe"; "Harbor Food Bank" beats "Harbor".

### Ambiguity (multiple canonicals share alias)
When two vocab entries share an alias (e.g. "Sam" → Sam Rivera + Sam Okafor):
1. **Prefer the entry whose `orgs` intersects with org names mentioned elsewhere in the doc.** Doc says "Harbor Food Bank" → prefer the Sam whose `orgs` includes "Harbor Food Bank".
2. **If no candidate's `orgs` intersects with org names in the doc, SKIP the wikilink.** Leave surface as plain text. Do NOT default to "the one with non-empty orgs" — that mislinks across contexts (picking the Sam at Acme for a food bank meeting just because the other Sam has empty orgs is wrong).
3. Same applies if all candidates have empty `orgs` — SKIP.

Rule of thumb: better to under-link than mislink. Manual `[[ ]]` later is cheaper than fixing wrong links.

### Ghost-file mode (proper nouns not in vocab)
- Identify capitalized multi-word phrases that look like names: "Dana Whitfield", "Kestrel", "Cascadia". One-word capitalized that's clearly a proper noun: also annotate (judgment call).
- Wikilink with surface form as canonical: `[[Dana Whitfield]]`. Obsidian renders unresolved; clicking creates.
- **Apply the same first-mention-per-doc rule.**
- **Don't ghost-link these false-positive types:**
  - Day/month names: "Wednesday", "May", "Tuesday"
  - Generic titles: "Executive Director", "CEO", "Manager", "Board" (alone — but "Harbor Food Bank Board" is fine if multi-word and contextual)
  - Common nouns even if capitalized (start of sentence): "The", "Their"
  - Numbers / IDs: "May 12", "9:30 AM"
  - Program / product names that are common words: "Bridge" alone (vs "Acme Bridge" which IS a proper noun)
  - **Self-name variants** from the exclusion list

### Product / technology materiality (ghost mode)
A named product / platform / technology gets a ghost link **only when it is a *subject* of the work** — the thing being evaluated, built on, integrated, or decided about (`[[MS Dynamics]]`, `[[Salesforce]]`, `[[Postgres]]`). **Skip incidental tooling** — software used only to *run* the conversation, not discuss it: video/chat/office plumbing like Teams, Slack, Zoom, Google Meet, SharePoint, Outlook, Webex. Linking incidental tooling mints hub nodes that falsely connect unrelated meetings by coincidence of tooling. The exclusion list is the hard-skip backstop for the common cases; this rule generalizes it — apply the *subject vs. plumbing* test to any tool not on the list. When genuinely ambiguous, under-link (skip).

### Canonicalization (surface-form collapse)
One entity = one node. Collapse known surface-form variants of a product/tech to a single canonical:
- **Vocab entry exists** → always use its canonical + alias form (`[[MS Dynamics|Dynamics]]`). Seed these in the vault (an org note `MS Dynamics.md` with alias `Dynamics`), so a bare "Dynamics" resolves to the one node.
- **Ghost mode (not yet in vocab)** → link the **fullest canonical form** the doc makes clear, not the shortest surface token: "Dynamics" / "MS Dynamics" / "Microsoft Dynamics" all → `[[MS Dynamics]]` (use `[[MS Dynamics|Dynamics]]` when the surface reads "Dynamics"). Don't mint two nodes for one product because the transcript abbreviated it. If the canonical is unclear, prefer the form the doc uses most.

### Hard skips (never annotate)
- Inside code blocks (```) and inline code (`x`).
- Inside existing wikilinks (`[[x]]`).
- Inside markdown link text (`[text](url)`) or bare URLs.

## When to use

- Orchestrator pass: a call or transcript processor annotates the transcript and its summary.
- Standalone: user has a draft note and wants Kepano-style first-mention links applied retroactively.

## When NOT to use

- Bulk vault-wide re-linking — use a linker plugin or a dedicated script.
- Aggressive auto-tagging of every common word — that's a different problem.

## Step 0: Preflight

Confirm input file exists. Confirm the Obsidian CLI is reachable. Resolve the vault (`--vault`, else `$OBSIDIAN_VAULT`, else ask).

**Recording the map.** When `prepare-vocab.sh` prints `record: <vault>=<path>` on stderr, discovery found the folder and the map lacks it. Add or replace that vault's pair in `ANNOTATE_WIKILINKS_DIRS` in the `env` block of `~/.claude/settings.json`: read the file and edit only that key. The setting reaches new sessions only.

**First run, or several folders.** `prepare-vocab.sh` exits 3 and prints `candidate:` lines on stdout: the vault's `annotate-wikilinks` folders when there are several, else suggestions under the vault's top-level config folders (names containing config, settings, meta or system). Then:

1. Show the user the candidates and ask which to use, or for another path relative to the vault root. The path must end in `annotate-wikilinks`. Do not pick one silently, even when there is only one.
2. Rerun with `ANNOTATE_WIKILINKS_DIR=<path>` for this run; the script creates the folder.
3. Record `<vault>=<path>` in the map, as above.
4. Offer to copy `<skill-dir>/exclusions.md` into the new folder and add the user's own name variants.

**Hard input-size ceiling (MANDATORY — run FIRST, before vocab/subagent).** Step 2 re-emits the ENTIRE input through an LLM; above a few KB this hits a ~50% duplicate-body failure and Step 4 then RETRIES, doubling the cost on exactly the inputs that fail. A large transcript fed straight in can hang a caller for hours. Guard at the entry point:

```bash
<skill-dir>/check-ceiling.sh "$INPUT_FILE" || exit 1
# for inline text: <skill-dir>/check-ceiling.sh --text "$INPUT_TEXT" || exit 1
```

Above ~8KB / ~1500 words the guard exits 1 loudly ("input NKB … exceeds ceiling — annotate a summary, not raw") in seconds — no vocab build, no LLM re-emit. **This is not a hang; it is the fix.** The caller (orchestrator or user) must feed a SUMMARY, not the raw transcript. Do NOT bypass the guard to "just try it" on a large file.

## Step 1: Prepare vocab (cached, pre-filtered)

```bash
# Pre-filter vocab against the doc text. Reuses the vault-side cache if fresh
# (24h TTL). A vault vocab of ~13KB typically filters to ~1KB.
<skill-dir>/prepare-vocab.sh \
  --vault <vault> \
  --text "$INPUT_FILE" \
  > /tmp/annotate-vocab-$$.json
```

The script:
- Rebuilds the cache at `<data dir>/vocab.json` if missing, older than 24h, or older than `config.json`.
- Without `--text`, prints full vocab to stdout.
- With `--text`, pre-filters to entries whose canonical or alias matches the doc (case-insensitive whole-word). Typical filtered count is single digits.

**Cache invalidation:** TTL-based (24h). Use `--refresh` to force rebuild.

Load exclusions. The vault override replaces the skill default entirely:

```bash
DATA_DIR="$VAULT_ROOT/$(<skill-dir>/prepare-vocab.sh --vault <vault> --print-data-dir)"
EXCLUSIONS_FILE="$DATA_DIR/exclusions.md"
[[ -f "$EXCLUSIONS_FILE" ]] || EXCLUSIONS_FILE="<skill-dir>/exclusions.md"
EXCLUSIONS=$(grep -vE '^\s*(#|$)' "$EXCLUSIONS_FILE")
```

(`VAULT_ROOT` is the vault's folder: `obsidian vault=<vault> eval code="this.app.vault.adapter.basePath"`.)

## Step 2: Annotation pass (strict prompt)

Run the pass in isolation so the caller's context stays clean. In Claude Code: Agent tool, `subagent_type: "general-purpose"`, a fast model such as `sonnet`. Without subagents, do the pass inline with the same prompt. Inline-pass the filtered vocab + exclusions + rules.

**Use this strict-output preamble verbatim at the top of the prompt** — without it, about half of long-input runs leak a multi-paragraph reasoning preface AND emit the body twice. Mitigating the failure mode at the prompt level beats catching it post-hoc:

```
CRITICAL OUTPUT RULES:
1. Your ENTIRE response is the annotated markdown. Nothing else.
2. Start the response with the literal first <=80 characters of the input.
3. Emit the content EXACTLY ONCE. Do not analyze, summarize, or repeat it.
4. No preamble. No reasoning trace. No "I'll apply...". No "Let me analyze...".
   No "Here's the output:". No trailing commentary. No "I've added X links".
5. Output length must be within +5% of input length (input is <N> bytes).
   If your draft is >X bytes (input × 1.05 + 100), you have duplicated content
   — STOP and re-emit once.
```

Substitute `<N>` and `X` from the actual input size.

The pass's job:
1. Apply the vocab matches (first-mention-per-doc with disambiguation).
2. Apply ghost-file links for proper nouns not in vocab (unless `--no-ghosts`).
3. Skip hard-skip regions (code/links/existing wikilinks).
4. Return ONLY the annotated markdown.

## Step 3: Strip preamble (residual cleanup)

The strict prompt eliminates most preamble. Still strip in case some leaks through. Save the pass's raw return text to a file, then:

```bash
<skill-dir>/strip-preamble.sh "$INPUT_FILE" /tmp/annotate-raw-<pid>.md > /tmp/annotate-out-<pid>.md
```

It keeps output from the first line containing the input's first line, and removes Claude Code Agent-harness `agentId:` lines.

## Step 4: Validate (length + duplicate-body check)

```bash
<skill-dir>/validate.sh "$INPUT_FILE" /tmp/annotate-out-<pid>.md
```

Runs all three checks (output length within +30% of input; line count not dropped; balanced `[[`/`]]`). Reason is printed on stderr. Exit codes:
- `0` pass: print the annotated markdown to stdout.
- `1` fail, retry allowed: re-run Step 2 ONCE with the stricter prompt; if it fails again, exit 1 and surface the diff.
- `2` fail, retry NOT allowed: input is above `CEILING_BYTES` (default 8192, env-overridable). Do not re-emit; a retry is a second full LLM re-emit, which doubles the cost of exactly the failing inputs. The Step 0 guard normally blocks such inputs, so this is defense-in-depth. Annotate a summary, not raw.

## Cleanup

```bash
rm -f /tmp/annotate-vocab-$$.json
```

(An orchestrator that runs multiple annotate calls in one run should keep the pre-filtered vocab around — pass `--run-id ID` so subsequent calls reuse `/tmp/annotate-vocab-$ID.json`.)

## Defaults

A starter `exclusions.md` ships beside this file: day and month names, generic titles, and incidental meeting tooling. It has no self-name entries. Copy it to `<data dir>/exclusions.md` and add your own name variants there; the vault override takes precedence over the skill default.

## Known gaps

- **Backlinks-derived org associations** (a person linked to an org only because they co-occur in meeting notes) are NOT in the vocab. `prepare-vocab.sh` skips that pass because `obsidian eval` crashes when iterating `getBacklinksForFile` over many entries in a single call. Workaround: add an explicit org wikilink to ambiguous-name person notes (for example `organization: "[[Harbor Food Bank]]"`); the skill picks that up.
- **Future:** batched backlinks aggregation via shell loop (one `obsidian eval` per person, accumulate in shell).

## Failure modes

- **No vocab found**: no note matched the configured types. Build returns empty array — ghost-file mode still runs. Check `config.json` against how the vault marks people and orgs.
- **Dropped content**: caught by Step 4 length/line checks. Retry then fail loud.
- **Output unbalanced wikilinks**: same — caught and retried.

## Notes

- Built to be reused by orchestrators (call, transcript, and video-summary processors). The orchestrator passes `--run-id` once so the vocab pre-filter loads once per run.
- The skill is intentionally conservative on ambiguity. Better to skip than mislink. User can manually link missed cases.
- Ghost-file mode follows Kepano's first-mention principle: link liberally, let the graph grow organically.
