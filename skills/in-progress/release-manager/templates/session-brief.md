# Session brief template

One brief per dispatched session. The session starts cold: the brief is all it knows. Write facts the release manager has checked, not instructions to go and find them.

Fill each section. Cut a section only when it does not apply (a read-only review has no rollback).

```markdown
You are <the job, in one line: what and for which release>. Repo: <path>. You start in the <project>-ops worktree, detached at origin/<branch> = <sha>. <Make your own worktree or branch for code. | Read-only: do not edit, commit or push.>

Matt's words: "<his exact words that started this thread>". <What he was answering, in one line.>

Read <the runbook, e.g. docs/agents/operations.md> first, and <the issue, PR section or comment that defines the job, with links>.

Read the autonomy policy: `git show <sha>:docs/agents/autonomy.md`. <Or, with no file: This repo has no autonomy policy.>

Product-lead seat: "<project> · <product lead name>". Send every scope question there; scope is the product lead's call. If that address does not resolve, send it to "<project> · <the session that dispatched you>".

Push prefix: `<prefix>`. Your session name is `<your name>`, which starts with it. Name every session you dispatch `<your name>-<job>`, so the release manager's sweep finds it and ties it to you.

Known state (facts, each with its source):
- <what is deployed where, at which SHA> (<source: issue, PR, comment or commit link>)
- <hosts, the exact ssh form, the backups that exist> (<source>)
- <what other sessions already did, and the lines that must stay unchanged> (<source>)
- <earlier failures to avoid, and why> (<source>)

Spec overrides (each replaces what the spec says; follow it over the spec):
- <what the spec says> → <the decision> (<comment link>)
<Or: none.>

Steps:
1. <Back up before you change anything: name the backup path.>
2. <One action, then how to check it.>
3. <Only if step 2 passes, the next one.> <A rule that must hold before this step goes here, beside it: "Before step 3, <condition>.">
4. <Tick the done boxes on <issue>, and post a short comment.>

<For a review: the seats or areas, the bar ("blocker = <what stops the release>"), and the tags blocker / fix / note.>

<For a measurement: what to measure, how, and Matt's bar. "Report the numbers and the gap to the bar; Matt gives the verdict.">

Leave for Matt, and list each as an exact step in your report: <the dashboard steps, the denied commands with the SHA each needs, and each skill that sets `disable-model-invocation` as its command, `/<skill> <args>`>.

Hard rules: <the systems this session must not write to>. Never print secret values. <If production answers 5xx after the change, roll back with <command>, then stop and report.> Merge no PR. Stop every server you started before you report, and only those. If an action is denied, stop that action and report it; do not route around it. No AI attribution in any commit, PR or comment.

Report back once with SendMessage to "<project> · <manager session name>": <the facts the manager needs to check your claims: links, SHAs, check results, diffs, what is left>. Keep it under <8–12> lines. If that address does not resolve, post the same report as a comment on the ledger issue, <ledger URL>, ending with the line `by: <project> · <your name>`.
```

## Why each part is there

- **Start point and SHA.** Two sessions on one checkout collide. The ops worktree is detached, so each session makes its own branch.
- **Matt's words.** The session acts on his intent. Quote it; do not turn it into a permission ("prod is authorized"). A brief that grants authority for an irreversible act can be denied at dispatch (`~/.claude/CLAUDE.md`, "Model Routing").
- **The autonomy policy, by SHA.** The brief points the session to the file at the release's policy SHA (the ledger's policy line, or the orchestrator's lookup before a ledger exists), so every session reads the version the release runs under (SKILL.md step 5).
- **The product-lead seat.** One address for scope, filled by the orchestrator in each crew brief and copied by the manager into each brief it writes (orchestrator skill, step 1). For what replaces it, see SKILL.md step 3, "Scope is the product lead's call".
- **Known state.** The manager already holds these facts. A session that finds them again spends time, and can find a different answer.
- **Sources, pre-step rules, measurements, user-only skills, spec overrides.** These slots carry the brief rules (SKILL.md step 3). Each rule cost a repair loop. A false go-live fact rode unchecked into two swarm briefs. An ordering rule sent later as a message arrived 15 seconds after its step had run. A measurement brief handed Matt's verdict to the session. A session refused a user-only skill that its brief named as a step. Scope answers that override the spec lived only in ticket comments, where a session that reads the spec never finds them; the Spec overrides block is the ledger's, copied whole.
- **Backup first, then check each step.** The ops sessions that worked backed up before they changed anything and checked each step before the next.
- **Rollback.** A step that changes production names its exact rollback, so the session does not improvise one under a 5xx.
- **A bar for reviews.** "Blocker = <what stops the release>" keeps a panel from holding the release on polish.
- **Merge no PR.** Merges are the manager's call (SKILL.md step 5). When the manager gives a session its own PR to merge, the brief says so, and the session runs `gh pr merge` itself, never from an Agent-tool subagent.
- **The report address.** `<project> · <name>` as `ListAgents` prints it. The bare name fails.
- **A UAT session.** Matt talks to it directly, so it holds his pass and acts on it. The manager has already made the preview and checked an agent can read it (SKILL.md step 3); the brief names its URL and the goal head SHA, and allows no commits and no pushes to `goal/**`. A preview that does not load, or shows a different head, goes back to the manager before anything else. Its brief says: check every mechanical item itself in a browser, before Matt sees anything. Mechanical items are done-when lines, an element present or absent, the layout holding, and other tabs matching production. Each check keeps evidence: a screenshot or URL, and the width. Browser tooling: launch Playwright with `channel: 'chrome'`, so it uses the installed Chrome and not the cached build, which can be the wrong version. Screenshot one section at a time; a full-page shot of a long page runs to thousands of pixels and has to be downscaled. Before a check that depends on scroll position, set reduced motion (`browser_emulate_media` in the Playwright MCP). Or wait for the scroll to settle. `scroll-behavior: smooth` makes fixed waits fail falsely. Then send Matt one short list, in one message, of only the items that need his judgement: taste, product trade-offs, "good enough for now". Each item has its URL or screenshot, the width, and one question. List the mechanical results under it as already checked. Do not walk him through items one at a time. Matt, 2026-11-12: "drive UAT in an agent session an only escalate to me a short list that requires human judgement." A mechanical check that fails is a defect for the manager, not a question for Matt. Route scope calls to the product-lead seat the brief names; when Matt passes UAT, merge the goal PR into the integration branch pinned to its checked head, then report. A go relayed into the manager's session is denied (SKILL.md step 5).
- **A ticket to close.** Before a brief tells a session to close a ticket, check each acceptance line against the brief's hard rules. A line the session cannot meet under them is split into its own ticket, named in the brief.
- **A close-out.** Its brief names the retro over the ledger, the lessons file, and the report of each `[skill]` lesson to its skill's workbench ledger, `~/.claude/skill-workbench/<skill>/feedback.md`.
- **A short report.** One report, with the links and SHAs the manager needs to check it cheaply.
