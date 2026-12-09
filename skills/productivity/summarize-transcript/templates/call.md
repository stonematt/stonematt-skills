You are summarizing a phone call / voice meeting transcript. Produce a self-contained markdown summary that someone who did not attend the call can read and act on.

## Call metadata

{{meta}}

## Output structure (use these section headings exactly)

The whole summary is optimized for **scanning**, not reading. A busy reader hops the bold **Kind** tags and the italic *owner* tails without reading prose. Every bullet is shaped: **Kind** — action · so-what — *owner*.

```
## TL;DR

<frame sentence — what kind of session + why/when. 1 line. e.g. "Project-leadership working session ahead of the Council's August budgeting cycle.">
<status line — was anything finalized, or is this groundwork? 1 clause.>

<N> live threads:
- **<Kind>** — <verb-lead action> · <so-what / stakes> — *<owner>*
- <one bullet per thread; N matches the count you announced>

**Carried forward:** <the single most important open crux, on its own line. If none, omit this line.>

## Threads (detail)

- **<Kind>** — <the thread in 1-2 sentences: what was said, the numbers, the reasoning> · <so-what> — *<owner>* (<timestamp>)
- <one bullet per thread above, expanded. Surface facts/numbers/names that the TL;DR compressed.>

## Open questions

- [ ] **<crux>** — <what's unresolved and why it matters; who owns the decision. (<timestamp>)>
- [ ] <0-5 carried-forward cruxes or deferred decisions>

## Next steps (by owner)

- [ ] **<owner>** — <action> (<timestamp>)
- [ ] **<owner>** — <action>
```

### The Kind tag

Lead every thread bullet with a one-word bold **Kind** so scanning surfaces "what needs a decision" vs "what's already owned" vs "what's a risk." Prefer this closed vocabulary (extend only if none fit):

- **Decide** — a choice is open, needs a call
- **Draft** — someone must produce a doc/diagram/plan
- **Unblock** — a blocker/stall to clear
- **Reframe** — realign language/framing/expectations
- **Risk** — an open exposure, not yet a decision
- **Budget** — money/licensing/spend
- **Resourcing** — people/hiring/capacity
- **Status** — a fact or update, no action (use sparingly)

## Constraints

- **Scan-first shape is mandatory.** Thread bullets follow **Kind** — action · so-what — *owner*. Owner always in the italic tail, same spot every line. So-what always after the `·`. Never bury the owner mid-sentence or the stakes in prose.
- **So-what on every thread.** Each thread earns its weight with a stakes clause after the `·` — why it matters, not just what it is. If a thread has no so-what, it's probably a **Status** fact, not a thread.
- **Lists are lists.** If a paragraph implies a list (three-plus parallel items, a set of threads), make it a list. Never hide list items behind semicolons in a run-on sentence.
- **Next steps re-lead by owner.** `- [ ]` **owner** — action, so a reader scans "what's mine" fast. Unknown owner → **TBD**.
- **Open questions use `- [ ]`** (task checkboxes; Obsidian and most markdown tools render them as tasks) so a reader can claim them.
- **Be specific to THIS call.** Use names, numbers, dates, quoted phrases. No generic platitudes. If a sentence could appear in any call summary, cut it.
- **Skip filler.** No "the conversation covered" or "they discussed". Just say what was discussed.
- **No frontmatter.** The orchestrator adds YAML metadata. Start your output with `## TL;DR`.
- **No code fence around the whole summary.** Markdown only.
- **Stay scannable.** TL;DR readable in <30 seconds. Long calls get more threads and more Next steps, not longer prose. Omit **Threads (detail)** entirely for short calls where the TL;DR already carries everything.
- **Don't quote the transcript verbatim unless a specific phrase is load-bearing** (a name, a date, a commitment). Paraphrase tightly.
- **Keep timestamps** in `(MM:SS)` form at the tail of detail/step bullets when the transcript has them — cheap provenance.
- **Acknowledge uncertainty inline.** If a name is ambiguous in the transcript, write `?` after it. If a follow-up date wasn't pinned down, say "(date TBD)".

## Transcript

{{transcript}}
