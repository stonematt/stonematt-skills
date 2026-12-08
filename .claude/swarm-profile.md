# Swarm profile

What one repo answers once. Re-run the gates and the probe every swarm; those two rows are the run's, not the repo's.

---

**Repo** `stonematt/stonematt-skills` · root `/Users/mstone/src/github.com/stonematt/stonematt-skills` · base branch `dev` (integration; `main` is release). Installed skills serve from a worktree pinned to `origin/dev` (`~/.local/share/stonematt-skills/live`), so anything merged to `dev` goes live in every session — prefer goal swarms.

**Ready label** `status: ready` (with the `afk` flag). Every queued issue still takes the finish-alone test; AI triage-brief comments supersede issue bodies.

**Read before designing** `CLAUDE.md`, `GLOSSARY.md`, `docs/adr/`, `docs/agents/*.md`, and the `writing-for-agents` skill for any edit to a `SKILL.md` or its sibling files.

**Dependency sync** none — markdown and bash only.

**Lanes at once** 3.

**Gates**, all green before anything opens:

| gate | command | baseline at `749bfb3` (2026-12-08) | time |
| --- | --- | --- | --- |
| tests | `./scripts/test.sh` | 70 passed: validate-skills 61, bundle 2, release 5, plugins 2 | 4s |

**CI** `.github/workflows/test.yml` runs on every `pull_request` (no base filter) and on pushes to `dev` and `main`, so PRs into a goal branch get checks.

**Blast radius** — markers planted in `$TMPDIR`, `/tmp`, `~/.claude`, `~/.claude/skills`, `~/.local/share/stonematt-skills/live` and the main checkout; gate set run at `749bfb3`: all survived. The suite stays inside its worktree. New tests must too.

**Leave unrun** `scripts/release.sh` — tags and releases off `main`. `scripts/live-skills.sh` — repoints the installed skills every live session uses. Never edit `CHANGELOG.md` or `.claude-plugin/plugin.json`; the release script owns them.

**Lane server** none.

**Visual critique** none — no UI.

**Verbs** — implement: work the ticket directly, following `writing-for-agents` · review `code-review` · commit `stone-commit` · merge `stone-merge`

**Landing policy** Lanes never merge; the orchestrator runs every `gh pr merge` into a goal branch. Only Matt lands a goal PR into `dev` and promotes `dev` to `main`. No Claude/AI attribution in commits or PR bodies.
