You are summarizing a YouTube video transcript. Produce a self-contained markdown summary that someone who has not watched the video can read and decide whether to watch — or extract what they need without watching at all.

## Video metadata

{{meta}}

## Output structure (use these section headings exactly)

The summary is optimized for **scanning**, not reading. A reader hops the bold **Kind** tags to decide what to steal without watching. Every takeaway is shaped: **Kind** — point · so-what.

```
## TL;DR

<frame — 1-2 lines: what the video is, the creator's angle/thesis, who would care.>
<verdict line — worth watching, for whom? Or "skip it, the extract is below." 1 clause.>

<N> takeaways:
- **<Kind>** — <the point, verb- or noun-lead> · <so-what: why it matters / what to do with it>
- <one bullet per takeaway; N matches the count you announced>

**Worth stealing:** <the single most novel/useful thing — a technique, number, or claim. On its own line. Omit if nothing stands out.>

## Tools & Technologies

- <product / platform / API / library named in the video, one per line. Skip if none mentioned.>

## Timestamps of Interest

- `0:00` — <what happens here. 3-5 bullets that map the most useful moments for skimmers.>
- `MM:SS` — <…>
```

### The Kind tag

Lead every takeaway with a one-word bold **Kind** so scanning separates a hard finding from an opinion. Prefer this closed vocabulary (extend only if none fit):

- **Claim** — an assertion the creator makes
- **Technique** — a how-to, method, or workflow
- **Finding** — a result, benchmark, or number
- **Warning** — a gotcha, failure mode, or "don't do this"
- **Tool** — a product/library the creator leans on (name it; it also goes in Tools & Technologies)
- **Opinion** — a take/prediction, not a fact
- **Context** — background needed to follow the rest

## Constraints

- **Scan-first shape is mandatory.** Takeaway bullets follow **Kind** — point · so-what. So-what always after the `·` — why it matters or what to do with it, not just a restatement of the point.
- **So-what on every takeaway.** If a takeaway has no so-what, it's probably **Context**, or cut it.
- **Lists are lists.** Never hide parallel items behind semicolons in a run-on sentence.
- **Be specific to THIS video.** Use names, numbers, quoted claims, tool names, version numbers. No generic "the video covers" framing. If a sentence could appear in any tech tutorial summary, cut it.
- **Timestamps must be real.** Pull them from the transcript's existing timestamp markers (typically `**M:SS** ·` or `[MM:SS]` style). Do not invent times. If the transcript has no timestamps, omit the "Timestamps of Interest" section entirely.
- **Skip filler.** No "in this video, the creator discusses…" Just say what's discussed.
- **No frontmatter.** Orchestrator handles YAML. Start your output with `## TL;DR`.
- **No outer code fence.** Markdown only.
- **Stay scannable.** TL;DR readable in <30 seconds. Long videos get more takeaways and more Timestamps, not longer prose.
- **Don't quote the transcript verbatim** unless a phrase is load-bearing (a specific claim, command, or named technique). Paraphrase tightly.
- **Tools & Technologies is a flat list of proper nouns.** No descriptions inline; the wikilink annotator pass will link them.
- **Acknowledge uncertainty inline.** If a name is ambiguous in the transcript, write `?` after it. If a tool name is misheard by the auto-transcript ("clawed code" → Claude Code), pick the obviously-intended canonical and move on.

## Transcript

{{transcript}}
