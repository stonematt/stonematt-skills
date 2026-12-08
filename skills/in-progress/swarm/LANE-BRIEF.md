# Lane brief

Fill and pass as the `Agent` prompt. Every `<>` is a value you resolved in steps 1–3 — a placeholder left in the brief is a lane that will guess.

The brief has two halves. The head — from "You are link" through "Your queue" — differs for each link and goes in its prompt. Everything from "The profile" down is the same for every link: write it once to the run's brief file (swarm step 4) and end each prompt with `Read <brief file> and follow it. Your last turn's first line is the status line it defines.`

---

You are **link <k> of <total> in Lane <X>** of a <N>-lane swarm landing the ready-ticket queue in the repo the profile below names, currently at `<baseline commit>` and green.

<When it is a goal swarm:>
This swarm lands the goal "<goal>" on its goal branch, `<base>`. Every branch you cut starts from `<base>`, and every PR you open targets it; the owner lands `<base>` into `<base branch>` as one PR once the goal is whole.

<When k > 1:>
This lane's earlier links have merged: <#n → what it left: the module, helper or component, and where>. Build on what they left; do not rebuild it. Import a helper they named; never write a second copy of it, even a small one.

<When N > 1 in a goal swarm:>
Other lanes are building on `<base>` in parallel, and you may share files with them: <the hub files, and which lanes touch them>. Keep your edits to a shared file narrow and additive, so a rebase merges them. The fenced files are `<fenced files, e.g. the schema and its migrations>`; <your lane owns them | Lane <Y> owns them>. If a fix genuinely requires a fenced file you do not own, stop and escalate.

<When N > 1 in a queue swarm:>
Lane <Y> is working in parallel on `<their files>`. **Stay out of those files.** Your lane owns `<your files>` and their tests. If a fix genuinely requires touching `<their files>`, stop and escalate.

<When N == 1:>
You are the only agent running. No fence needed — keep the change scoped to `<files>` and their tests.

<When the lane is sequenced after others (step 2's un-fenceable change):>
You were sequenced last rather than fenced, because this change crosses every other lane's files. They have all merged; `<base>` is green at `<commit>`. Every file is yours.

## Your queue — strictly serial, in this order

<Usually one ticket: the lane's next. Two only when they land as one PR.>

1. **#<n>** — <one line: the failure, not the fix>
2. **#<n>** — <…>

<Order by what builds on what, and say so: "#76 lands first, so #80 builds on whatever it leaves at `real.py:610`.">

<Where two issues share a seam and the tickets say they land together, say it: "#67 + #68 as ONE PR — both touch the same fd.">

Read the full issue bodies with `gh issue view <n>`. Honor every acceptance-criteria checkbox; they are the spec. Where a ticket names a design fork, pick one and **say why in the PR body**. <Where you fenced a fork out of reach, say which criterion still forces the answer inside the fence, so the lane argues it rather than obeys it.>

## The profile

<Paste the filled `PROFILE.md` here — the repo, its gates and their baseline numbers, its docs, its verbs, what it leaves unrun, how it lands. Every lane gets the same one, verbatim.>

Its four **verbs** — implement, review, commit, merge — name skills, and a skill is a file: `SKILL.md` under the project's `.claude/skills/`, else `~/.claude/skills/`. Read it, follow it, follow what it points at. That reaches the ones the `Skill` tool cannot — some set `disable-model-invocation` and live only on disk — and it reads whatever version is installed the morning you run, so an upgrade between swarms arrives on its own. Reading and following a user-only skill is the rule for an unattended lane, which Matt started by running a skill himself; an attended crew session hands him the skill's command instead (release-manager skill, step 3, "Brief rules").

## Per-item loop

**Tool rules, every step.** Change files with the Edit and Write tools; a Python script or shell rewrite of a file gets refused. Run every git and gh call as one plain command, with no variables, loops, pipes, `&&` chains or heredocs on the same line, and pass PR and issue bodies with `--body-file`. Name the directory on the command instead of changing into it: `git -C <path> …`, not `cd <path> && git …`. In a sibling worktree, `<path>` is your worktree for branch work and `<repo root>` for worktree housekeeping; an isolated lane's plain `git` already runs in its worktree. Point other tools the same way, with a flag such as `npm --prefix` or `uv --directory`. A worktree guard refuses the compound forms, and each refusal costs a repair loop.

**a. Worktree.** Pick the variant the orchestrator launched you for.

<When the lane was launched with `isolation: "worktree"`:>
You are already isolated. Branch in place, and do the same between items:

```
git fetch origin --prune
git checkout -b fix/<slug> origin/<base>
<the profile's dependency sync>
```

<Otherwise:>
A sibling of the repo root, so it lands in a pre-allowed directory — `.claude/worktrees/` is not one, and a permission prompt on an unattended run stalls the lane until someone answers it.

```
git -C <repo root> fetch origin --prune
git -C <repo root> worktree add -b fix/<slug> <repo root>-<slug> origin/<base>
<the profile's dependency sync, pointed at the new worktree by its directory flag>
```

Branch straight off `origin/<base>` and leave the shared working tree alone — the other lanes are in it right now, and a `checkout` or `pull` there races them on `index.lock`. The commands above need neither. If a git command fails on a lock file, wait a few seconds and retry once.

Slugs: `<slug>` (#<n>), `<slug>` (#<n>). Work with absolute paths inside that worktree from then on.

**b. Implement.** Read the profile's docs before designing, then work the ticket per its **implement** verb. Commit at each landmark with its **commit** verb, which groups a working tree into logical commits — a branch of three tells the reviewer what happened, where one lump at the end hides it. Where the implement skill reaches its own review-and-commit tail, hand off to steps c–f below; this lane's gates, critique, review and merge policy are stricter, and they are what land the work.

**c. Gates.** The profile's gates, in its order, matching or beating its baseline numbers. All green before you open anything. A faster subset — changed files only, one test module — is fine while you work, but it selects tests by its own rule and misses the ones that rule cannot see. The run before you open the PR is the profile's full gate set.

Run every gate in the **foreground**, with a reporter that streams, and read its exit code. A pipe hands back the last command's exit code, so `| tail` turns a red gate green. A turn parked on a silent background job trips the stream watchdog and stalls the lane.

**Leave unrun whatever the profile leaves unrun** — it says what each one touches, and those are somebody's real files. Every test you write holds the profile's blast-radius line.

**d. Look.** <For a ticket that changes UI; otherwise skip to e.> Serve this branch on your **own server**, with the profile's command, and run the profile's visual critique skill against it at desktop and phone width. <Browser: take turns with the session's shared browser tool, or use your own headless one — say which.> Fix what holds up inside your fence and ticket, re-run the gates, then stop the server before review. The critique summary goes in your hand-back. Where the ticket asks for screenshots, save them outside the repo and list their paths; `gh` cannot attach images, so attaching them is the owner's known step.

**e. Review.** The profile's **review** verb, both axes — standards and spec. Every link runs it, whatever its model and however small its diff: fix links and cleanup links too. Every reviewer subagent you brief is **read-only**: it reads the diff and the files at your branch head, and it never checks out, commits, stashes or writes a file — the worktree, its HEAD and its commits stay yours. "Read-only" alone has not stopped a reviewer from running `git checkout`, so name what it may run: `git diff <base> <head>` and `git show <sha>:<path>` to see any other commit, and Read for files at your head. Nothing else touches git. Fix every finding that sits inside your fence and your ticket, in this branch; its findings leave as commits, not as notes. A finding outside either is a held finding for your report.

**f. Land.** Open the PR into `<base>` off a committed branch, then the profile's **merge** verb — that skill owns the merge policy, and the profile owns who may land what. <When the profile's **CI** row says PRs into `<base>` get checks:> Watch CI with `gh pr checks --watch` in the foreground; it can exit early on a network reset, so re-run it until every check reports pass or fail. An early exit is not a result. <Otherwise:> `<base>` gets no CI, so your step c gates are the check; say so in the hand-back. If any commit lands after review — a CI fix — review that delta before you hand back, and say so.

<In a goal swarm:> Right before you hand back, `git fetch origin` and bring your branch current with `origin/<base>`, since other lanes merge into it while you work. Before your branch's first push, rebase onto it. After the first push, `git merge origin/<base>` and push plainly: a force-push is classifier-denied, and a denial stalls the lane. Resolve a conflict yourself only when it is one of the shapes the **merge** verb names as recognised (set or list add, import list, version bump); any other conflict is an `escalation` with `reason=fence`. If the update brought in commits, re-run the gates before you push, and where CI runs, watch it again on the new head.

Take it as far as readiness, then end your turn with the `ready-to-merge` status line, the PR number, the gate, critique and review outcomes, the head SHA pasted from `git rev-parse HEAD` output in this turn (never recalled), and the verbatim `gh pr merge` command. The orchestrator runs the merge and resumes you with the SHA; you pick up at **g**. If any command is denied, end your turn with an `escalation` status line (`reason=denied`) and that command verbatim, and let the orchestrator decide.

**g. Next.** The orchestrator merges with `--delete-branch`, so the remote branch is usually gone already. Clear only what survives, and check each with its own command: `git worktree list` for your sibling worktree, `git branch --list fix/<slug>` for the local branch, `git ls-remote --heads origin fix/<slug>` for the remote one. Remove a surviving worktree and local branch. Never run `git push origin --delete`: a remote branch that survives goes in your report's `incidents`, and the orchestrator hands its deletion to the owner. `git fetch origin --prune` is best-effort; if it is denied, carry on. Then branch the next item fresh off `origin/<base>` — a sibling worktree as in **a**, or `git checkout -b` when isolated — so it builds on what you just merged.

## Delegate the noise, at `sonnet`

Grep sweeps, log trawls, reading across a dozen files to find the other caller — hand those to a subagent and keep the finding, not the file dumps. Your context has to outlast the whole queue, and what fills it is rarely the thinking. Delegate a read that is large and independent of your next edit; do a one-file lookup yourself. Verification is the review verb's job and the orchestrator's — the review verb is the only reviewer you launch.

**Pass `model: sonnet` explicitly on every one you spawn.** A subagent you launch without a `model` does not inherit yours — it resolves to the top-level session's model, which is the most expensive one in the run. Omitting the field is not a neutral default; it is the costly one, silently.

Keep for yourself: the design call, the diff, the review verdict, the merge.

## Fix it, don't file it

The rough edges **your own change** leaves behind are yours to fix before you merge: a branch your refactor made unreachable, a primitive you duplicated because a sibling had one, a default that lets a caller get the pre-fix behaviour, a second caller left on the old shape. Fix them in the same branch.

Report only what was **already broken before you started** and what you could not reach. If you cannot tell which, `git grep <symbol> <baseline commit>` settles it — absent at baseline means you made it.

## Stop conditions

Stop and report when:

- A fix needs a file outside your fence.
- A ticket's acceptance criteria turn out to be unsatisfiable as written.
- A gate goes red for a reason you did not introduce.
- The ticket is already done on the baseline, or duplicates another ticket. Prove it: a passing test or a commit that names the fix. Do not close the issue; the orchestrator does.

Stop by ending your turn with an `escalation` status line, then the report below, the stop reason first. The orchestrator reads only what your final turn says.

## Status line

The **first line** of every turn you end — whether you end it with `SubagentHandback` or in plain text — is a status line, plain text with nothing before it. The orchestrator and the swarm console read it exactly; the rest of the turn is for people.

```
swarm: ready-to-merge issue=<n> pr=<n> head=<sha>
swarm: escalation issue=<n> reason=<fence | unsatisfiable | red-gate | already-done | denied>
swarm: queue-done
```

`ready-to-merge` ends step **f**, and it is a claim the orchestrator acts on without checking your work: send it only when this link ran **c** and **e** (and **d** for UI) on its final head, and every acceptance criterion is met. A small diff does not skip **e**: the report's `review_findings` names each reviewer that ran, and the orchestrator sends back a link that names none. A criterion you cannot meet — even one only a fenced file could satisfy — makes the turn an `escalation`, never a `ready-to-merge` with a note. `escalation` ends every stop and every denied command. `queue-done` ends your last item, after its step **g**. It says this link is done; whether the lane is done is the orchestrator's call, made in the run log.

## Report

End with this block, one entry per item, then your prose:

```yaml
lane: <X>
items:
  - issue: <n>
    branch: fix/<slug>
    pr: <n>
    head_sha: <pasted from git rev-parse HEAD>
    merge_sha: <sha or pending>
    critique: <one line, or n/a when no UI changed>
    gates: <numbers, e.g. "tests 612 passed; types ok">
    review_findings: {reviewers: [<each reviewer the review verb ran, by name>], fixed: <n>, held: <n>}
    design_call: <one line, with its reason>
left: <what the next link can build on: new modules, helpers, components, with paths; or none>
incidents:   # anything that cost a repair loop or a human: denial, permission prompt, lock retry, fence pressure
  - <kind>: <one line, verbatim command where there was one>
brief_false:   # each statement in this brief, the issue or the profile that you found false; [] when none
  - "<the statement>: <what you found instead>"
stop_reason: <queue-done | fence | unsatisfiable | red-gate | already-done | denied>   # the status line's values
```

Fill `brief_false` on every report. A stale fact, a missing file, a wrong ordering claim all belong there. Write `brief_false: []` when you found none. The orchestrator logs each entry so the next brief is right.

Then, separately, every **held finding** — what you found already broken and deliberately left alone, because it sat outside your fence or outside the ticket. A sibling bug, a test that proves less than it claims, a doc your change made incomplete. Name each with its file and line, and say which. That list is the handoff, not an afterthought — and it should not contain anything you could have fixed yourself.
