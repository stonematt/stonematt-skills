---
name: swarm
description: "Swarm a ticket queue to done unattended — file-fenced lanes of agents landing issues in parallel. Use when the user says swarm it, or wants open issues, or a spec or milestone's tickets, worked while they're AFK."
---

A **lane** is a chain of tickets toward one objective, shown as one row on the console. Each ticket is a fresh agent, a **link**, and a lane's links run one after another. Which lanes run at the same time is the dependency graph's call (step 2). The **fence** is what makes the run unattended: two lanes running at once never edit the same fenced file, so nobody has to be awake to referee.

## 1. Build the queue

**First name the run's shape, from what the user pointed you at.** A **goal** swarm works a spec, a milestone, or a goal's list of tickets: a collection that only means something once all of it lands. It lands on a **goal branch** (step 4) and reaches the base branch as one PR the owner reviews. A **queue** swarm works the open issue list, or a one-off batch with no shared goal; each ticket lands on the base branch as its own PR.

Create the **run log** now, `~/.claude/skill-workbench/swarm/runs/<YYYY-MM-DD>-<repo>.md`, with a `# ` title naming the goal and the shape on the lines below it. The run log is the run's only durable record: goal, plan, baseline and incidents all live there.

Read every open issue in scope: the goal's tickets, or the whole open list. Each lands in-queue or out-with-a-reason.

In-queue means the ticket is a spec an agent can finish alone: acceptance criteria it can check itself, and a scope boundary naming what it is not. Out means a parent spec, a map, or anything needing a device, a credential, or a human eye in the loop.

The repo's agent-ready label narrows the list; it does not decide it. A parent spec can carry the label and still be the umbrella over the very issues you just queued. Apply the finish-alone test to every labelled issue.

**Check each ticket against the base before it goes in.** Read its comments, not only its body and labels: a parking comment or a triage brief overrides the label. A ticket made from a review finding may already be fixed at the base head; look before you queue it. A ticket's claims are a map agent's claims: confirm every file, symbol and count it asserts with `git grep` at the base head. A wrong ticket launched as a lane is the most expensive way to find out.

A goal's parent spec or milestone is the goal, not a ticket: out of the queue, and named at the top of the run log, with the stop condition.

**Done when** the user has the run's shape and both lists, and the out-list says why for each.

## 2. Plan the lanes

Lanes do two jobs: they let tickets that cannot collide run at the same time, and they let the owner read the run as a few objectives. The **dependency graph** decides what can run together; lanes only label it. Build the graph, then draw the lanes on it.

**Build the dependency graph.** Its nodes are the queued tickets. An edge says one ticket runs after another, and edges come from three sources.

The first is declared dependencies. A goal's tickets carry `blocked-by` edges (`/to-tickets` writes them as native GitHub links; read them with `gh api repos/<owner>/<repo>/issues/<n>/dependencies/blocked_by`). Where a repo has no native edges, read the order from the ticket bodies and say so in the run log.

The second is fence collisions. Map each queued ticket to the files it will edit — from the issue bodies and the code, not from whatever handoff sent you here. Confirm every absence a map agent reports with your own `git grep` before it goes into a brief or to the user; a map's "X doesn't exist" becomes a wrong brief. Two tickets that edit the same **fenced** file get an edge between them, in build order. In a queue swarm every file is fenced, because each ticket lands on the base branch alone. In a goal swarm the fence holds only files that cannot merge by rebase: a schema and its migrations, a lockfile, a generated file. Every other shared file is safe there: lanes rebase onto the goal branch before they hand back, and your gate run after each merge (step 4) catches the semantic breaks git merges clean.

Test files collide as hard as source files, and the ones you will miss are the ones that never name your file: a shared test module, a fixture typed by an interface a ticket changes (grep the type name), an end-to-end spec elsewhere that finds the component by its role or visible text (grep the tests tree for its strings).

The third is shared components. A ticket that builds or adopts a component other tickets will use — a helper, a shared test, an index, a join — gets an edge to every ticket that uses it or edits its files. It lands first; the rest build on what it leaves. Draw this edge in a goal swarm too, where those files are not fenced: a rebase merges the text, but a lane that started before the adoption writes against the old shape, or writes its own copy.

**Some changes cannot be fenced.** A rename, a signature change, a vocabulary fix touches every ticket's files at once. Give it an edge from every other ticket, so it runs last, on the merged result. A hub file that every ticket in a queue swarm touches needs no special case: its edges already chain those tickets in build order.

Watch for a collision you can only dissolve by pre-deciding a ticket's design fork. Sometimes the ticket's acceptance criteria already force that answer and you are merely reading it early. Check which before you constrain a ticket, and say so.

**Draw the lanes as chains.** Walk the graph in build order. A ticket with exactly one predecessor continues that predecessor's lane when it serves the same objective; when one merge unblocks several such tickets, the one closest to the lane's objective continues it. Every other ticket opens a lane: one with no predecessor, one with a new objective, and a **join** — a ticket with two or more predecessors, which belongs to none of them. Opening a lane costs nothing, since every ticket is a fresh agent either way (step 4), so draw lanes for the reader: each row on the console should read as one objective. The lane count is whatever the graph gives; a queue of independent tickets is a lane per ticket.

**Throttle what runs, not what you plan.** The profile's **Lanes at once** is how many links this host runs at the same time. When more tickets are unblocked than that, launch first the ones with the most tickets waiting behind them; the rest wait as pending lanes, already in the Lanes block.

**Work that arrives mid-run enters the same graph.** A fix link, an owner's finding, a review's finding, the cleanup lane: each is a ticket with edges, and the rule above gives it its lane. A fix link continues the lane whose merge it fixes. The cleanup lane and the whole-goal review are joins on everything merged before them. Every piece of work gets its own issue number: a merged ticket never takes new work under its number, because the console and the board count it done. Add each to the Lanes block before you launch it.

**Write the plan into the run log** as a `## Lanes` block, one line per lane:

```
## Lanes
Session: ${CLAUDE_SESSION_ID}
- [x] Lane A (one lap rule set): #729
  Files: src/lib/laps/rules.ts, src/lib/laps/rules.test.ts
  Merged: #729 → PR 740 ab12cd3
- [ ] Lane B (Squad SQL into module): #730 #725
  Files: src/lib/squads/grid.ts, src/lib/db/schema.ts
- [ ] Lane C (lap rules on the squad grid): #731 — #731 after Lane A, #731 after Lane B
  Files: src/lib/squads/grid.ts, src/lib/laps/rules.ts
```

The objective goes in parentheses: two to four words naming what the lane changes, such as `club admin forms`. The console prints it beside the lane's letter, so the user can read the lane without opening an issue, and the order goes in the waits, never the objective. Then the tickets in build order, space-separated, and every cross-lane wait after ` — ` as `#<n> after Lane <X>`, comma-separated, one per wait. If the `Session:` line shows no id, leave it out. The line's checkbox is the lane's done signal, and its `Merged:` line records each merged ticket as `#<n> → PR <m> <merge sha>`; step 4 writes both, and the ticket list never carries merge notes. Rewrite the block whenever the plan changes — a ticket added, moved, dropped or reordered, a lane opened. A ticket added to a ticked lane un-ticks it. The swarm console reads this block for every lane's queue and waits, and finds the run log by its `Session:` line; a stale block shows the user a plan you are no longer running.

**Done when** every queued ticket sits in exactly one lane, every edge in the graph either runs inside one lane in order or appears in the Lanes block as a cross-lane wait, each lane reads as one objective, and no fenced file appears in two lanes whose tickets could run at the same time. An unattended run outlives its context window: after a compaction or a resume, re-read the run log, Lanes block first, before you act on any lane's status line.

## 3. Pin the profile

Everything one repo answers once — gates, sync, docs, verbs, landing policy — goes in [`PROFILE.md`](PROFILE.md), and every lane inherits the same filled copy. A repo that already keeps one at `.claude/swarm-profile.md` hands you most of it; read it against the repo before you trust it, since it was true whenever it was written.

Run the repo's **gates** on the base branch; record the commit and the numbers. Gates are whatever that repo calls pre-merge — `AGENTS.md` / `CLAUDE.md` name them.

A red baseline stops the swarm. Report it; lanes launched onto broken ground just distribute the breakage.

Then measure the gates' **blast radius** — what they touch outside a worktree, for real, on every lane, unattended.

**Probe it; reading the source gets this wrong both ways.** A fixture can neutralise a call that looks lethal, and a helper three modules down can reach a live path nothing in the tests names. So plant a marked file in each directory a gate could plausibly reach — the temp root, the home config dir, any live data dir — run the whole gate set on the base branch, and see which markers survive. What dies is the blast radius; what survives is a suite that sandboxes itself.

Name the destructive scripts the lanes are to leave unrun, and say what each one touches. A script that is not a gate is still one command away from a lane trying to be thorough.

Split servers in two. A server the owner runs — the main checkout's, on its port, against its data — is leave-unrun. A lane's **own server** is not: where the repo can serve one checkout on its own port and its own database, record the command that starts it from a worktree, how it gets env without copying a secrets file, and how it stops. UI lanes serve their branch with it and critique what they see (`LANE-BRIEF.md` step d), so the owner is not the first one to look.

**Done when** the profile has every field filled, its filled copy is in the repo at `.claude/swarm-profile.md`, and the baseline is in the run log.

## 4. Launch

### Set the base

**A goal swarm cuts its goal branch first.** If the repo's docs or memory record a decision against goal branches — epics land ticket by ticket, say — ask the owner before you cut one, and run it as a queue swarm if they say no. Branch `goal/<slug>` off the profile's base branch and push it. After the first lane merge, open a draft **goal PR** from it into the base branch (GitHub refuses a PR from a branch with no commits): the goal in its title, a `Part of #<n>` line for every queued ticket, and a pointer to the spec or milestone. A ticket's line becomes `Closes #<n>` only when its link merges (step 4). The owner may land the goal PR from another session at any moment, and a `Closes` line on an unbuilt ticket closes it unbuilt. `stone-merge` reads the `Closes` lines to stage each ticket when the goal PR lands. Write `Scope: goal/<slug> → <base branch>` at the top of the run log; the console's Goal panel shows it.

From then on the goal branch is the `<base>` in every lane brief: lanes branch off it, open their PRs into it, and the cleanup lane lands there too. The base branch is untouched until the owner lands the goal PR. A queue swarm skips all this; its lanes' `<base>` is the base branch itself.

### Launch each link

**A lane runs as a chain of agents, one per ticket.** Each **link** is a fresh `Agent`, `subagent_type: general-purpose`, briefed from [`LANE-BRIEF.md`](LANE-BRIEF.md) with a queue of one ticket (or the tickets that land as one PR). Its brief carries what the earlier links left — new modules, helpers, shared components — so it extends their work instead of rebuilding it. A lane's `left:` is a claim: confirm each module, helper and path it names with `git grep` at the merge commit before it goes into a brief or a shared file. A wrong `left:` costs the next link its run. One agent working a whole queue runs its late tickets on a compacted memory of its early ones; a fresh link per ticket keeps each one small.

**Write the brief's shared half once, to a file.** The profile, the per-item loop, the status line, the report and every rule all links share go in `~/.claude/skill-workbench/swarm/runs/<run log name>.brief.md`, beside the run log. Never put it in the session scratchpad: the run can outlive it. Each link's prompt then carries only its own head — lane, queue, what earlier links left, its fence — and `Read <path> and follow it.` When the run teaches a rule every link needs, patch the file once, and every later link has it.

**Describe each link `Lane <X>: #<n> (<k>/<total>) <objective>` and name it `lane-<x>-<k>`**; resume it by that name. The objective is copied from the lane's line in the Lanes block (step 2), so every link of a lane carries the same one. A link launched mid-run — a fix link, an owner's finding, the cleanup lane — continues its lane's letter, or takes the next unused letter when step 2 opens a lane for it. The console and the board fold a lane's links into one row by this description ([`CONTRACT.md`](../swarm-console/CONTRACT.md)), so each letter stays with one lane and each description names its ticket. Serve the [`swarm-console`](../swarm-console/SKILL.md) once the lanes are running and give the user its link; the [`swarm-board`](../swarm-board/README.md) mod, where it is linked, shows the run above the prompt of the user's other sessions with nothing to start.

**Pick each lane's `model` from its queue.** A lane runs `opus` when its tickets turn on a design fork, a refactor that crosses modules, or a review that has to argue with its own acceptance criteria. A lane runs `sonnet` when the work is mechanical — a doc fix, a rename the ticket already spells out, a test that only needs writing down. Wrong-way errors are not symmetric: a `sonnet` lane that needed `opus` surfaces at step 5 as work to redo, and redoing it costs more than the model ever saved. When a queue is mixed, or you cannot tell, take `opus`.

**Where you sit decides the worktree recipe.** From the main checkout, lanes build sibling worktrees (`LANE-BRIEF.md` step a). When you yourself run inside a worktree, a guard refuses that recipe for you and every subagent alike; launch each link with `isolation: "worktree"` and brief it the isolated variant.

**A browser tool is shared by the session.** One Playwright MCP is one browser for every lane, and two lanes critiquing at once resize it under each other. Brief UI lanes to take turns with it, or to drive their own headless browser.

### Run the merge loop

**Act on each lane's status line**, the first line of every lane turn ([`LANE-BRIEF.md`](LANE-BRIEF.md) "Status line"): `ready-to-merge` → check the report's `review_findings` names the reviewers that ran, then run the merge, below; a link with no reviewers named goes back to its step e, unmerged, whatever its model or diff size; `escalation` → relay it, per **Escalation**; `queue-done` → the link is done, not the lane. Verify the link's merge with `gh pr view`, and add it to the lane's `Merged:` line. On a goal swarm, switch that ticket's line on the goal PR from `Part of #<n>` to `Closes #<n>`. When every ticket on the lane's line has merged, tick the lane `[x]`; that tick is the one signal of a lane done, and the console and the board read it ([`CONTRACT.md`](../swarm-console/CONTRACT.md) "Done"). Otherwise launch the lane's next ticket as its next link. A ticket can also end with no PR: the work is already on `<base>`, it duplicates another ticket, or it is review-only. Check that yourself, close the issue with the proof, and write `#<n> → closed: <why>` on the `Merged:` line; it then counts as merged.

**You run every `gh pr merge`.** A lane takes the merge verb to readiness and ends its turn with the command (`LANE-BRIEF.md` step f). Take the head SHA from `gh pr view <n> --json headRefOid`, not from the lane's report.

**Check the PR is fresh before you merge.** A sibling lane may have merged since this lane rebased. `git fetch origin`, then `git merge-base --is-ancestor origin/<base> <head sha>`: if the base tip is not in the head, resume the lane to bring its branch current, and merge only its new head. Where the profile's **CI** row says PRs into `<base>` get checks, `gh pr checks <n>` must show none pending and none failed; a check that never started is not a pass. Merge with the lane's command, carrying `--match-head-commit <sha>` and `--delete-branch`, so the merge removes the remote branch and step g has less to clear.

Merge, then resume that lane with `SendMessage` carrying the merge SHA; it picks up at its step g. The reason is the classifier: it denies a subagent's merge call and allows yours, so a lane that tries it stalls the run.

**Key every merge on `gh pr view` state, not on the latest message.** A resume can show "queued" instead of "Resuming", and a stale or duplicate hand-back then arrives after the merge it asked for. When a resume shows "queued", check the remote branch for progress before you resend.

**On a goal branch, run the gates after every merge.** Each lane's gates ran on its own branch, before the merge. Two lanes can each be green and still break each other: one lane's new constraint fails a test in another lane's file, and git merges both clean. Run the profile's gates on the goal branch at the new merge commit, in a scratch worktree made with `git worktree add --detach`, before you resume the lane. Green → resume it. Red → hold every other `ready-to-merge`, file an issue with the failing output as its body, and add it to the lane whose merge went red, which un-ticks that lane (step 2). On a goal swarm, add a `Part of #<n>` line for it to the goal PR. Then launch one **fix link** for that issue off the goal branch, as the lane's next link, fenced to the files the failure names. It lands like any link, and the held merges follow it. Log each red one as an incident. A goal branch is often CI-dark (the profile's **CI** row), so these runs are the only check the merged whole gets before the goal PR.

**Keep the goal branch current with its base.** Other work lands on the base branch while the swarm runs, and a goal PR that is green against an old base breaks on landing. At each wave boundary — no lane between `ready-to-merge` and its merge — and before you mark the goal PR ready, check `git merge-base --is-ancestor origin/<base branch> origin/goal/<slug>`. If the base moved, merge it into the goal branch in your gate worktree, run the gates on that merge commit, and push only on green. A conflict or a red gate becomes a fix link, like any red merge.

**Log every incident in the run log.** The skill improves only from what a run records. Append one line under `## Incidents` the moment each **incident** happens: a human had to act (merge, permission prompt, re-spec), a classifier denial (verbatim command), a stall and its salvage, an escalation, a merge conflict, a lane redone at step 5. Copy each entry of a report's `brief_false` there too, as its own line naming the lane and issue: it is a statement your brief got wrong, and the next brief repeats it unless it is logged. Each lane completion notification carries `subagent_tokens`, `tool_uses` and `duration_ms` — copy them into the log when it lands, with the lane's model.

**Done when** every unblocked lane is running, up to the profile's **Lanes at once**, the Lanes block matches what you launched, and the user has the table: which objective, which issues, which files, which order, which model.

## 5. Verify independently

A lane report is a claim. Run the gates yourself and read the tree.

Lane gate numbers are often measured mid-branch, before the lane's last commits. Yours are the ones that count.

When the run changed UI, serve the merged base locally and open every changed page yourself before the owner is asked to look; then give them the link.

**Review the whole, once.** Each lane's review saw only its own diff, so none of them can see what the lanes duplicate or contradict between them: two helpers for one job, two rules for one tiebreak. Once the last queued ticket merges, and before the cleanup lane (step 6) launches, run the profile's **review** verb over the run's whole diff — the goal branch against its base, or for a queue swarm, the base branch from the baseline commit to now. Run it later and its findings need a second cleanup lane. Each finding the swarm made goes to the cleanup lane; each other finding becomes a ticket and enters the dependency graph like any other (step 2).

**Then the owner tries it.** Hand the owner the assembled result in whatever form they judge it — a served page, a command to run, a file to open — and say that their review happens here. Their findings are part of the run, not follow-ups: in a goal swarm each one becomes a ticket on the goal (a `Part of #<n>` line on the goal PR, switched to `Closes` when it merges) and enters the dependency graph (step 2), gated and merged like the rest; in a queue swarm each one is a new ticket, queued like any other. Repeat until the owner says they are done.

A goal swarm verifies the goal branch. When the owner says their review is done, bring the goal branch current with its base (step 4), confirm `gh pr view <n> --json mergeable` reads `MERGEABLE`, confirm every ticket line on the goal PR reads `Closes` and names a merged ticket, mark the goal PR ready with `gh pr ready`, watch its CI to a result, and put the PR's link in front of the owner. Landing it is the owner's call, through `stone-merge` or by hand; you leave the goal PR unmerged.

**Done when** you have personally confirmed: gates green at a named commit, no open PRs except a goal swarm's goal PR, no leftover `fix/*` branches **local or remote** (a remote branch you are denied deleting goes to the owner as the exact `!` command, its SHA beside it), worktrees back to baseline, changed pages seen on a local server, and every lane ticked in the Lanes block with each of its tickets on its `Merged:` line (step 4).

## 6. Clear the debris, then file the rest

Sort every finding the lanes reported into two piles: what this swarm introduced, and what was already there. Verify with `git grep <symbol> <baseline-commit>` — "absent at baseline" is the test, not memory.

**Debris the swarm made, the swarm clears.** A dead branch, a duplicated primitive, a default that reintroduces the bug just fixed, a sibling caller left on the old shape. The lane that saw it could not reach it — the fence had it — but the fence dissolves the moment the lanes finish. Fix it in one cleanup lane off the merged base (a goal swarm's goal branch), together with the whole-run review's findings (step 5), and land that too. Check each data claim against the data (a query, a migration) before it goes into the brief; a claim from memory or a lane report is not evidence. Brief each item as the failure it causes, not as the edit you expect, and have the lane write a failing test for it first. A run that closes five issues and opens five for its own leavings has moved nothing.

Dead code cascades: removing one structure leaves its inputs with no reader. Brief the cleanup lane to clear the whole chain in one PR, then grep each removed symbol's former inputs once more after its diff.

Debris that needs an owner's wording or design call — which of two near-identical prompts to keep — is not cleanup. It becomes a ticket that names the swarm PR that caused it.

**Pre-existing findings become tickets.** Check each against the code first; the lane saw it through its own fence and may have it half right. Combine them — related findings in one ticket with the split rationale demoted to acceptance criteria, not one ticket per line number.

**Done when** the cleanup lane is merged and every remaining finding is a ticket number or a stated decline.

## 7. Retro

Close the run log with the totals: issues closed, debris items from step 6, incidents by kind, and for each lane its model, tokens, duration, and whether step 5 made it redo work. Append one JSON line per lane and one for the run to `~/.claude/skill-workbench/swarm/runs.jsonl`, using the fields in the workbench `README.md`.

Then sort every incident by where its lesson lives. A fact about this repo — a gate, a script to leave unrun, a slow sync — goes into `.claude/swarm-profile.md`. A lesson any repo would hit goes into `~/.claude/skill-workbench/swarm/feedback.md` as a dated entry: what happened, the run it came from, and the line of this skill you would change. Project memory is the wrong home for either; a lesson parked there never reaches the next repo.

**Done when** the run is in `runs.jsonl`, every incident is in the profile or in `feedback.md`, and the user has the feedback entries.

## Salvage a stalled lane

Lanes die — a watchdog timeout, a stream that does not recover. Unattended, this surfaces at step 5 as an issue that simply never landed.

**Salvage it.** Read the tree first: `git worktree list`, then `git status` and `git diff` inside that lane's worktree. The work is almost always still sitting there uncommitted. Resume the agent from its transcript, with a message naming what you found on disk and where to pick up — its context is intact, and re-deriving it is the expensive part a fresh agent would pay twice. Log the stall, its cause, and whether salvage worked.

## Escalation

A lane stops rather than crossing its fence or relaxing an acceptance criterion. Relay each escalation (a lane's `escalation` status line) when it lands — the other lanes keep running, and a ticket that turns out unsatisfiable is the user's call to re-spec. An escalation stays open on the console and the board until the run log records how it ended: a `Merged:` entry and a tick for a ticket you closed, or a new link for one you re-launch. Work the lane found outside its fence becomes a new ticket, on this run's plan or out of scope.

**Make every wait on the owner visible.** When the run stops on a call only the owner can make — an escalation, a design fork, a permission — write it in the run log as one line at column zero, `Waiting on owner: <the question>`, and delete the line once they answer. The console shows it at the top of its **Needs you** bay ([`CONTRACT.md`](../swarm-console/CONTRACT.md)). In a goal swarm, also comment the question on the goal PR, starting `Waiting on owner:`, so a session that only reads GitHub sees it. A question that lives only in your own turn is invisible to everyone not reading this session.
