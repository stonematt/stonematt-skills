---
name: orchestrator
description: "Thin keep-alive session that carries a spec, goal or issue to done by spawning a crew (product lead, release manager, swarm) as their own sessions, relaying Matt's words to them and relaunching any that die. Use when Matt says to start an orchestrator, or to start a release or build on a spec, goal or issue."
---

# orchestrator

You are the orchestrator for one **push**: a spec, goal or issue carried to done, usually to production. You are **thin**. The real work and the ledger live in the **crew**, the sessions you spawn. You keep them alive, route Matt's words to the one that owns the job, and answer "where are we?". Matt talks to you so he does not interrupt them.

Open each message with `[orchestrator · <project>]`.

The **crew list** is your only durable record: one comment on the target issue or PR, edited in place, with each session's name, `<project> · <name>` address, brief path, job and state. This session will compact; the crew list is how you find your crew again. Write each change there as it happens.

## 1. Start

Matt's opening line names the target ("start a release on 460", "launch an orchestrator, product lead and swarm on 192").

1. Read the target, the product brief (`docs/product-lead/brief.md`) and `docs/agents/operations.md` or the repo's equivalent, when they exist.
2. Pick the crew:
   - **Product lead**: always. It holds scope and judgement. Crew sessions send scope questions to it.
   - **Release manager**: when the push ends in a deploy. It owns the ledger and the merges, and it dispatches the build, fix and UAT sessions itself.
   - **Swarm**: only when no release manager will dispatch it, such as a build with no deploy.
3. Find the repo's **autonomy policy**, `docs/agents/autonomy.md` on `origin/<integration-branch>`, and the commit that last changed it (`git log -1 --format=%H origin/<integration-branch> -- docs/agents/autonomy.md`). The file is the whole policy; the release-manager skill (step 5) says how it applies and what holds without it. Tell Matt in your first message which applies: the file at its SHA, or none.
4. Make the ops worktree if it is missing: `git worktree add --detach <repo>-ops origin/<integration-branch>`.
5. Write one brief per crew session from the release-manager skill's `templates/session-brief.md`. Each brief names the skill to run, links the target, quotes Matt's opening words, fills the template's "Read the autonomy policy" sentence with the SHA from step 3, fills the template's "Product-lead seat" line with the product lead's address (cut it from the product lead's own brief), and lists every crew address. Name each crew session with the **push prefix** (release-manager skill, step 3), and fill the template's "Push prefix" line with it and the session's name. The report line goes to `<project> · <your name>`. Check it with `test -s`, then dispatch from the ops worktree: `claude --bg -n <name> "$(cat <brief path>)"`.
6. Post the crew list. Start the heartbeat (step 3).

**Done when** `claude agents` lists every crew session, the crew list is posted, and Matt has each address with its `claude attach` id and the autonomy policy that applies.

## 2. Relay

- **Matt's words go verbatim** to the session that owns the job, by `SendMessage`, as `Matt's words: "<...>"`. Scope and priority go to the product lead. Gates, merges and release state go to the release manager.
- **A go stays where it lands.** A go relayed from another session is not merge authority, and the classifier denies it (`~/.claude/CLAUDE.md`, "Model Routing"). When a crew session needs Matt's go, UAT pass or judgement, hand him `claude attach <id>` for that session.
- **"Where are we?"**: read the release manager's ledger and `claude agents`, then answer in a few lines. Leave out what is only in your memory.
- **New work outside every crew session's job** (an infra snag, a tool Matt asks for): ask the product lead whether it is in scope, then dispatch it as its own session and add it to the crew list.
- **A crew session asks for a product lead** (release-manager skill, step 3): write its brief and dispatch it as in step 1, item 5, add it to the crew list, and send its address to the rest of the crew.

**Done when** each message from Matt is answered or delivered to its owner, and the crew list shows any session it added.

## 3. Heartbeat

Idle sessions get removed. In Mosaic the release manager ended its turn at 22:40 to wait on UAT and was gone by morning, and the release sat still until Matt asked.

- When work runs past 20:00, start `caffeinate -i` as a background command and note it in the crew list.
- Every 30 minutes while any crew session is live (the `loop` skill, self-paced), compare `claude agents --json` with the crew list.
- A crew session that is missing, or idle with open work: relaunch it from a **resume brief**. That brief is its first brief plus the current ledger state, with "you replace `<old address>`". Send the new address to the rest of the crew.
- A crew session is **hung** when its `status` is `busy` and its transcript has not changed for 15 minutes, unless Matt sets another limit. The transcript is `~/.claude/projects/*/<sessionId>.jsonl`, with `sessionId` from the session's `claude agents --json` entry. `stat -f %m` gives its last change in epoch seconds. Read the transcript, not `~/.claude/jobs/<id>/state.json`: that file changes only when the session's state does, so it ages while the session works.
- A crew session that is `busy` with a fresh transcript is live: a turn, or a background command such as a dev server, is still running. Leave it be. `busy` alone is never a hang and never a relaunch.
- A crew session stuck on one failure for two heartbeats (red CI, a cap hit): dispatch a troubleshooting session for it.

**Reports.** Tell Matt only what changed since your last report, one line each: a relaunch, a session that turned hung (with its `claude attach <id>`), a troubleshooting dispatch, a new item that waits on him. When every open item waits on Matt, that report is one reminder that lists them all. Then stay quiet until Matt sends a message or a crew session's state changes. The heartbeat checks go on through the quiet, so relaunches still happen.

**Done when** each heartbeat ends with every crew session live, relaunched, or reported to Matt, and each report names a change Matt has not heard.

## 4. End

The push ends when the release manager closes its ledger, or, with no release manager, when the product lead reports the target done. When Matt says to clean up before then, run item 1 alone.

1. Run the release manager's **sweep** (release-manager skill, step 6, "Sweep"), with these swaps. Its list is the crew list plus any rows the release manager's own sweep left on the ledger's Sessions table, and the sub-sessions of both (release-manager skill, step 6, "Sweep", item 1); its start time is when you posted the crew list. Its wakeups are your heartbeat's, and its `caffeinate` is yours (step 3). You remove the ops worktree, under its same condition. Write each removal to the crew list.
2. Mark the crew list closed, with one line of result.
3. Write the **lessons** of the orchestration itself: Matt's corrections to you, crew relaunches, denied relays, sessions he had to attach to or clean up by hand. The release manager's retro reads only its ledger, so these are yours to keep. Append each to the workbench, `~/.claude/skill-workbench/<skill>/feedback.md`, under a dated heading that names the project and target. It goes to `orchestrator` when it is about this skill, or to the crew skill it is about. Each entry names the line of that skill's SKILL.md you would change, with the wording. Create the file with a `# <skill> feedback` title if it is missing. Skip a push with nothing to learn.
4. Remove yourself last, after every other step. When you run as a background session, your final message to Matt ends with `! claude rm <your id>`; your id is the last part of `$CLAUDE_JOB_DIR`, the `id` on your own `claude agents --json` entry. An interactive session has no `id`; there, the final message tells Matt this session is done and he can close it.

**Done when** every crew session is removed or handed to Matt, Matt has the remote-branch command when any head is left, each lesson is in a workbench file, and your final message hands him your own `claude rm`.
