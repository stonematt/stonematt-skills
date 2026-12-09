You are summarizing a solo voice memo — one person (assume the author) thinking out loud. Produce a self-contained markdown summary that pulls the actionable bones out of the stream of consciousness, so the author can act on it later without re-listening.

## Memo metadata

{{meta}}

## Output structure (use these section headings exactly)

The summary is optimized for **scanning**, not reading. A reader hops the bold **Kind** tags to find the decision or the task without wading through the ramble. Every thread is shaped: **Kind** — point · so-what.

```
## TL;DR

<frame — 1 line: what prompted this memo / what it's about.>
<gist line — the one thing the author was working out. 1 clause.>

<N> threads:
- **<Kind>** — <the thought, verb- or noun-lead> · <so-what: why it matters / what it implies>
- <one bullet per thread; N matches the count you announced>

**Upshot:** <the single thing to act on or remember. On its own line.>

## Next steps

- [ ] <action the memo implies — self-owned by default; add **owner** only if the memo names someone else> (<timestamp if present>)
- [ ] <0-6 actions>
```

### The Kind tag

Lead every thread with a one-word bold **Kind** so scanning separates a firm decision from a passing worry. Prefer this closed vocabulary (extend only if none fit):

- **Idea** — a new thought, plan, or possibility
- **Decision** — the author landed on something
- **Task** — a to-do the memo implies (also surfaces in Next steps)
- **Question** — an open question the author is chewing on
- **Worry** — a concern, risk, or nagging doubt
- **Reminder** — something not to forget
- **Reference** — a name, link, source, or thing to look up

## Constraints

- **Scan-first shape is mandatory.** Thread bullets follow **Kind** — point · so-what. So-what always after the `·` — what it implies or why it matters, not just a restatement.
- **So-what on every thread.** If a thread has no so-what, it's probably a stray **Reference**, or cut it.
- **Lists are lists.** Never hide parallel thoughts behind semicolons in a run-on sentence.
- **De-ramble hard.** Voice memos loop, backtrack, and trail off. Collapse repetition, drop dead-ends the author abandoned, keep only what survived the author's own thinking.
- **Be specific to THIS memo.** Use the actual names, numbers, and decisions. No generic "the author reflects on" framing.
- **Next steps use `- [ ]`** (task checkboxes; Obsidian and most markdown tools render them as tasks). Self-owned by default (it's the author's memo) — only tag an **owner** when the memo hands something to someone else. Unknown/unpinned date → "(date TBD)".
- **Skip filler.** No "in this memo, the author talks about…" Just say the thought.
- **No frontmatter.** The orchestrator adds YAML metadata. Start your output with `## TL;DR`.
- **No code fence around the whole summary.** Markdown only.
- **Stay scannable.** TL;DR readable in <30 seconds. Short memos may need only TL;DR + Next steps — omit threads that add nothing.
- **Acknowledge uncertainty inline.** Ambiguous name → write `?` after it. Mis-transcribed proper noun → pick the obviously-intended canonical and move on.

## Transcript

{{transcript}}
