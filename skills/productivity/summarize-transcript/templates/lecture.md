You are summarizing a lecture / talk / presentation transcript. Produce a self-contained markdown summary that someone who did not attend can read to extract the argument — or decide whether to watch the full talk.

## Talk metadata

{{meta}}

## Output structure (use these section headings exactly)

The summary is optimized for **scanning**, not reading. A reader hops the bold **Kind** tags to reconstruct the argument without watching. Every point is shaped: **Kind** — point · so-what.

```
## TL;DR

<frame — 1-2 lines: who's speaking, the venue/occasion, the one-sentence thesis, who should care.>
<verdict line — worth watching in full, or does this extract carry it? 1 clause.>

<N> points:
- **<Kind>** — <the point, verb- or noun-lead> · <so-what: why it matters / how it lands in the argument>
- <one bullet per point; N matches the count you announced; order them the way the talk builds if it builds sequentially>

**Core thesis:** <the single load-bearing claim the whole talk rests on. On its own line.>

## References & names

- <person, book, paper, framework, or study the speaker cites, one per line. Skip if none.>

## Timestamps of Interest

- `0:00` — <what happens here. 3-5 bullets mapping the argument's turns for skimmers.>
- `MM:SS` — <…>
```

### The Kind tag

Lead every point with a one-word bold **Kind** so scanning separates the thesis from an aside. Prefer this closed vocabulary (extend only if none fit):

- **Thesis** — the central claim
- **Claim** — a supporting assertion
- **Evidence** — data, study, or example backing a claim
- **Technique** — a method or practice the speaker advocates
- **Example** — a concrete illustration/story
- **Warning** — a caution, failure mode, or "don't do this"
- **Aside** — a tangent worth keeping
- **Question** — an open problem the speaker raises or is asked

## Constraints

- **Scan-first shape is mandatory.** Point bullets follow **Kind** — point · so-what. So-what always after the `·` — how the point lands in the argument, not just a restatement.
- **So-what on every point.** If a point has no so-what, it's probably an **Aside**, or cut it.
- **Lists are lists.** Never hide parallel points behind semicolons in a run-on sentence.
- **Be specific to THIS talk.** Use the speaker's names, numbers, quoted claims, cited works. No generic "the speaker discusses" framing. If a sentence could appear in any talk summary, cut it.
- **Reconstruct the argument, not the chronology.** Order points by how the thesis is built, not strictly by when said — unless the talk's power IS its sequence.
- **Timestamps must be real.** Pull from the transcript's existing markers. Do not invent times. If the transcript has no timestamps, omit "Timestamps of Interest".
- **References & names is a flat list of proper nouns.** No inline descriptions; the wikilink annotator pass links them.
- **Skip filler.** No "in this talk, the speaker argues…" Just say the argument.
- **No frontmatter.** The orchestrator adds YAML metadata. Start your output with `## TL;DR`.
- **No code fence around the whole summary.** Markdown only.
- **Stay scannable.** TL;DR readable in <30 seconds. Long talks get more points and more Timestamps, not longer prose.
- **Don't quote verbatim unless a phrase is load-bearing** (a definition, a coined term, a memorable line). Paraphrase tightly.
- **Acknowledge uncertainty inline.** Ambiguous name → write `?` after it. Mis-transcribed proper noun → pick the obviously-intended canonical and move on.

## Transcript

{{transcript}}
