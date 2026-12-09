---
name: summarize-transcript
description: Generate a self-contained summary markdown from a transcript file. Genre-aware via `--genre {call,youtube,lecture,memo}`; each genre has a prompt template that lives in the skill (default) and can be overridden per Obsidian vault. Use when an orchestrator (a call or video-transcript processor, etc.) needs a transcript distilled to its actionable bones, or when a user asks "summarize this transcript". Triggers on `/summarize-transcript`, "summarize this transcript", "TL;DR this call", or any direct request to summarize a transcript file. Output is plain markdown, no frontmatter.
---

# Summarize Transcript

Pure summarization primitive. Transcript text in → genre-shaped summary markdown out. No vault writes; the caller stitches the summary into a note.

## Contract

**Input:**
- `TRANSCRIPT_PATH` — absolute path to a plain-text transcript file.
- `--genre {call,youtube,lecture,memo}` — selects the prompt template. Required.
- `--meta JSON` — optional. JSON object passed into the template as `{{meta}}`. Typical keys: `title`, `date`, `time`, `duration_sec`, `participants`, `source`. Useful when the model needs participant or context hints.
- `--vault NAME` — optional. Obsidian vault to look in for template overrides. Falls back to `$OBSIDIAN_VAULT`. With neither, the skill defaults are used.

**Template lookup:** first match wins.
1. Vault override: `<override dir>/templates/<genre>.md`, where the override dir is a folder named `summarize-transcript` in the vault (see **Vault overrides** below).
2. Skill default: `<skill-dir>/templates/<genre>.md`.

The template actually loaded is part of the cache key, so editing an override invalidates only that genre's cache.

**Cache:** `${XDG_CACHE_HOME:-~/.cache}/summarize-transcript/<sha256(transcript)>_<sha256(template)>/summary.md`. Entries unused for 14 days are removed.

**Output:** summary markdown to stdout (and cached at the path above). No YAML frontmatter: the caller writes its own.

`<skill-dir>` below is the folder this file is in.

## Requirements

- `bash`, `shasum`, `awk`, `find`.
- An agent that can dispatch a subagent (Claude Code's Agent tool). Without one, run Step 3 inline.
- Optional: the `obsidian` CLI with Obsidian running, only for vault overrides.

## When to use

- An orchestrator (for example a call processor or a video-transcript processor) needs the actionable distillation of a long transcript.
- User wants a quick summary of a transcript they've already got on disk.

## When NOT to use

- Audio in hand → transcribe it first with a speech-to-text tool.
- Wikilink annotation → that's `/annotate-wikilinks`.
- Filing into a vault → that's the caller's job.

## Step 0: Preflight

Confirm `TRANSCRIPT_PATH` exists and is non-empty. Confirm `--genre` is one of `{call,youtube,lecture,memo}`.

## Step 1: Resolve template

```bash
TEMPLATE_PATH=$(<skill-dir>/resolve-template.sh <genre> [<vault>])
```

Implements the lookup above. Exits 1 with `no template for genre <X>` if neither exists. If it prints `record: <vault>=<path>` on stderr, see **Vault overrides**.

## Step 2: Cache lookup

```bash
KEY=$(<skill-dir>/cache.sh key "$TRANSCRIPT_PATH" "$TEMPLATE_PATH")
<skill-dir>/cache.sh get "$KEY"
```

`get` prints the cached summary and exits 0 on a hit (refreshing mtime, and running the 14-day GC); exit 1 is a miss, so continue to Step 3.

## Step 3: Subagent dispatch (cache miss)

Spawn a subagent with **Sonnet** to run the actual summarization. This isolates the 10K-word transcript from the orchestrator's context.

Use the Agent tool with `model: "sonnet"` and `subagent_type: "general-purpose"`. Prompt structure:

1. Read template file at `TEMPLATE_PATH`.
2. Substitute `{{meta}}` with the `--meta` JSON value (pretty-printed YAML if possible; raw JSON if not).
3. Substitute `{{transcript}}` with the full transcript content (`cat $TRANSCRIPT_PATH`).
4. Instruct the subagent to return **only the summary markdown** — no preamble, no code fence around the whole thing.

Capture the subagent's return text as the summary.

## Step 4: Strip subagent preamble

Sonnet subagents prefix output with a short reasoning block (~50% of runs) despite "return ONLY" instructions. Treat this as expected, not a failure mode.

Write the subagent's raw return text to a temp file: `RAW=$(mktemp)`. `cache.sh put` (Step 5) strips everything before the first markdown heading line (`^## ` or `^# Summary`; templates may lead with headings other than `## TL;DR`) and drops trailing harness `agentId: ...` lines. It refuses an empty result.

## Step 5: Persist and emit

```bash
CACHE_PATH=$(<skill-dir>/cache.sh put "$KEY" "$RAW") && cat "$CACHE_PATH"; rm -f "$RAW"
```

A non-zero exit means the subagent returned nothing recognizable: retry per Failure modes; never write an empty cache entry. The orchestrator emits the cat output as the summary.

## Failure modes

- **Missing transcript file**: exit 1 with `no such transcript`.
- **Unknown genre**: exit 1 with `unknown genre` and list available templates.
- **No template found**: exit 1 with `no template for genre <X>`.
- **Subagent returned nothing**: exit 1 with `summary empty`; do NOT write empty cache entry.
- **Subagent returned with fences or fully missing heading**: if Step 4 strip yields empty, retry once with stricter "Start your response with the template's first heading. No preface." Then exit 1 if still empty.

## Adding genres

Drop a new file at `<skill-dir>/templates/<genre>.md` (or in a vault's override `templates/` folder) and add it to **Available templates** below. No code changes needed.

## Available templates

- `call.md` — phone calls, voice memos, recorded meetings. Scan-first: TL;DR (kind-tagged thread list) + Threads (detail) + Open questions + Next steps (by owner).
- `youtube.md` — long-form video transcripts. Scan-first: TL;DR (kind-tagged takeaway list) + Tools & Technologies + Timestamps of Interest.
- `lecture.md` — talks/presentations. Scan-first: TL;DR (kind-tagged point list + Core thesis) + References & names + Timestamps of Interest.
- `memo.md` — solo voice memos. Scan-first: TL;DR (kind-tagged thread list + Upshot) + Next steps.

All four genres share the scan-first shape: **Kind** — point · so-what bullets, a break-out line (Carried forward / Worth stealing / Core thesis / Upshot), lists-are-lists. Each keeps its own Kind vocabulary and genre sections.

## Notes

- The template file IS the prompt-version key. Editing a template invalidates its cache only (other genres unaffected).
- Default Sonnet model — calibrated for pattern extraction at this scale. Don't burn Opus cycles here.

## Vault overrides

To change a template for one vault, make a folder named `summarize-transcript` anywhere in the vault (not inside a dot folder, so Obsidian Sync and git carry it), with a `templates/` folder holding `<genre>.md` files. Copy the skill default as a starting point. Genres without an override use the default.

`resolve-template.sh` finds the folder in this order:
1. `$SUMMARIZE_TRANSCRIPT_DIR`: an explicit path, relative to the vault root.
2. `$SUMMARIZE_TRANSCRIPT_DIRS`: a lookup map in the `env` block of `~/.claude/settings.json`, `"vault=path;vault=path"`. A fast path only: an entry whose folder is gone is ignored.
3. Discovery: the one `summarize-transcript` folder in the vault, outside dot folders.

**Recording the map.** When the script prints `record: <vault>=<path>` on stderr, discovery found the folder and the map lacks it. Add or replace that vault's pair in `SUMMARIZE_TRANSCRIPT_DIRS` in `~/.claude/settings.json`: read the file and edit only that key. The setting reaches new sessions only.
