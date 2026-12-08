# Release ledger template

The ledger is a GitHub issue titled `Release: <initiative>`, labelled `release`, linked from the spec and the goal PR. Its body is the template below. The release manager edits the body (`gh issue edit <n> --body-file`) each time a fact lands, and reads it again on every wake.

Every line a session adds or changes ends with `by: <project> · <name>`, its own address (SKILL.md step 2); the sample lines below leave it out to stay short, except on Waits and orders. Re-read the body before each edit. The ledger holds no friction counts: denial, guard and hand-off counts go in the retro only.

Keep it to facts: SHAs, URLs, issue links, check results and dates. A line is done only when the release manager has checked it, not when a session says so.

```markdown
# Release: <initiative>

Started <YYYY-MM-DD>. Matt: "<his words that started the release>"
Spec: <link> · goal PR: <link> · release PR: <link or none yet>
Integration branch `<dev>` · release branch `<main>` · ops worktree `<path>`
Manager session: <project> · <name>
Autonomy policy: `docs/agents/autonomy.md` at `<sha>` <or, with no file: none, so Matt decides each irreversible call>

## Preconditions

Each external precondition the spec lists, with its owner and the check that proves it. A line with no result holds the plan (SKILL.md step 1).

- [ ] <what: a DNS change, an account, a vendor approval> · owner: <who> · check: <what proves it> · result: <the check's result, date> <or: risk accepted by Matt: "<his words>", <date>>

## Spec overrides

Each decision that overrides the spec, linked to the comment that made it.

- <what the spec says> → <the decision>, decided by <who>, <date> — <comment link>

## Gate

Each check that must pass before the release merge.

- [ ] Goal PR checks green at `<sha>`
- [ ] Parking or gate note: "<the note>" — <comment link>
- [ ] Parked: <candidate, linked> · waits on: <the Gate line or condition that holds it> · note: "<the note>" — <comment link>
- [ ] Review panel verdict: <ship | fix | rethink> — <comment link>
- [ ] Blocker <link> closed
- [ ] Matt's UAT on the goal branch preview passed: "<his words>", <date> (before the goal PR merges into the integration branch)
- [ ] Goal PR merged into `<dev>` at `<sha>` (by the UAT session, on Matt's pass)
- [ ] Release head equals a tested tree: `git diff --stat <tested-sha> <release-head>` empty
- [ ] Matt says go: "<his words>", <date> <or, when the policy allows the merge: allowed by the autonomy policy: "<its rule>">

## Go-live

Each step from the release merge to production verified. A step that changes production names its rollback.

- [ ] Merge release PR <link> at `<sha>`
- [ ] Deploy <what, where> · rollback: <exact command>
- [ ] Verify <URL>: <the checks: loads, endpoints answer 200, data age>
- [ ] Point <host or job> at the release branch · old state: <branch, HEAD> · rollback: <step>

## Sessions

Times are `YYYY-MM-DD HH:mm PT`. Opened is when you dispatched the session. Closed stays empty until the session ends. Cause is why it ended (`finished`, `died`, `stopped by Matt`, `superseded by <name>`), empty while it runs.

| Name | Address | Brief | Touches | State | Opened | Closed | Cause | By |
|---|---|---|---|---|---|---|---|---|
| <name> | <project> · <name> | `<brief path>` | <files, branches, data, hosts> | running / reported <date> / done | <time> | <time> | <cause> | <writer's address> |

## Waits on Matt

Each item is the exact step or `!` command, with the SHA or host it needs, then when it opened and why it waits. It closes with his answer, or as `dropped: <why>`, and gets its close time at the same edit.

A line may carry `default: <x> from <date>`: what takes effect on that date if Matt has not answered. A Gate risk carries both (SKILL.md step 4). A `Scope call:` line leaves the field out (SKILL.md step 3). A product lead's scope line carries `default: <x>` with no date: it is only a recommendation, and nothing takes effect until Matt answers.

- [ ] <Gate line at risk, linked> · default: <your recommended default> from <YYYY-MM-DD> · opened <YYYY-MM-DD HH:mm PT> · cause: <the report that put it at risk> · by: <writer's address>
- [ ] `! git push origin --delete <branch> <branch> …` (one line for every merged head: `<branch>` at `<sha>`, …) · opened <YYYY-MM-DD HH:mm PT> · cause: <what put it here> · by: <writer's address>
- [x] <dashboard step, in his words> · opened <YYYY-MM-DD HH:mm PT> · closed <YYYY-MM-DD HH:mm PT> · cause: <what put it here> · answer: "<his words>" <or: dropped: <why>> · by: <writer's address>

## Matt's orders

Each order Matt gives, in his words. An order that overrides the spec also goes in **Spec overrides**; point to it here instead of copying it.

- <YYYY-MM-DD HH:mm PT> · direct, in <session address> · "<his words>" → <what you did or will do> · by: <writer's address>
- <YYYY-MM-DD HH:mm PT> · relayed by <address> · it said Matt said: "<the relay's words>" → <what you did or will do; a relay is not his go; tick a line only on his own word> · by: <writer's address>

## Decisions

- <YYYY-MM-DD> <what was decided, by whom, and why>

## Close

- [ ] Production verified: <URL, deployment id, result, date>
- [ ] Spec closed, or each open child named as deferred
- [ ] Product brief initiative line updated
- [ ] Status page written
- [ ] Every open item above is done, filed, or a Waits-on-Matt line
- [ ] Sweep run: sessions, servers and heads gone or Waits-on-Matt lines
- [ ] Retro run over this ledger; lessons in `docs/product-lead/lessons.md`
```
