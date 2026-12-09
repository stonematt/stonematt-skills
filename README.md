# stonematt-skills

Cross-surface Claude Code / Codex / opencode / claude.ai skills authored by Matt Stone.

Skills with common names are namespaced `stone-*` so they install into a shared
central store (`~/.agents/skills`) without colliding with same-named skills from
other packs. Distinctive names, like `obsidian-quick-capture`, ship bare.
The prefix only changes the explicit slash command (`/stone-commit`) — natural-language
triggers ("commit this", "write a journal") are unaffected.

## Install

Pick your path by the app you run. There are two mechanisms: a **filesystem
install** (one command, covers every coding agent) and a **manual zip upload**
(for the claude.ai chat app, which has no filesystem).

> **Two different "desktop apps" — don't conflate them.** The **Claude Code
> desktop app** (Anthropic's coding tool, Mac/Windows) is a *filesystem* agent —
> use the npx path. The **claude.ai desktop app** (the chat app, same as the
> iOS/Android app) has *no* filesystem — use the zip path.

| Your app | Path |
|----------|------|
| Claude Code — terminal CLI | npx, or the plugin marketplace |
| Claude Code — desktop app (Mac/Win) | plugin marketplace (no terminal), or npx — shares `~/.claude/skills` with the CLI |
| Codex / opencode | npx (filesystem) |
| claude.ai — desktop app / web / mobile | zip upload |

### Filesystem agents — Claude Code (CLI or desktop app), Codex, opencode

```bash
npx skills@latest add stonematt/stonematt-skills
```

Pick the skills and agents in the interactive prompt. The CLI copies them into
`~/.agents/skills` and symlinks them into each agent. Re-run to update.

The **Claude Code desktop app** reads the same user-scope `~/.claude/skills/` as
the terminal CLI, so a single install on a machine serves both. If a skill
doesn't appear in the desktop app after installing, restart it (or re-run the
command) so it re-scans the skills directory.

**Developing this repo?** Live-symlink the working copy into `~/.claude/skills` instead:

```bash
./scripts/link-skills.sh
```

This links the working-copy skills into both `~/.claude/skills` and
`~/.agents/skills` for Claude Code and Codex dogfooding.

### Claude Code — plugin marketplace (no terminal needed)

Claude Code (CLI or desktop app) can install the whole pack as a plugin straight
from this repo — handy if you'd rather not run `npx` in a terminal:

```
/plugin marketplace add stonematt/stonematt-skills
/plugin install stonematt-skills@stonematt-skills
```

Skills load namespaced as `/stonematt-skills:stone-commit` (natural-language
triggers like "commit this" are unchanged). Claude Code only — Codex and opencode
have no plugin system, so use the npx path above for those.

### Claude Code on the web (cloud sessions)

A cloud session starts from a fresh container, so nothing on the Mac reaches it. Paste this into the cloud environment's **Setup script** (the environment menu in the session title bar, then Edit). Each new session then gets this pack, Matt Pocock's skills, and the cloud copy of the user-scope `CLAUDE.md`:

```bash
git clone -q --depth 1 --branch dev https://github.com/stonematt/stonematt-skills.git /tmp/stonematt-skills \
  && bash /tmp/stonematt-skills/cloud/install.sh
exit 0
```

[`cloud/install.sh`](./cloud/install.sh) says what it copies; [`cloud/user-CLAUDE.md`](./cloud/user-CLAUDE.md) is the cloud `CLAUDE.md`. It tracks `dev`, as the local install does. The setup script runs when a container is built, so a change reaches the next fresh session.

### claude.ai chat app — desktop, web, mobile

claude.ai (the chat app — **not** the Claude Code desktop app above) has no CLI
or filesystem install. Upload a zip by hand via **Settings → Customize →
Skills**. Uploaded skills are tied to your claude.ai account, so one upload is
available wherever you're signed in (web, desktop, mobile). This path is
best-effort for the MVP until bundle compatibility is validated against the
current uploader. Build one per skill:

```bash
./scripts/build-claudeai-zip.sh stone-commit   # → stone-commit.zip
```

## Skills

**engineering/** — [stone-commit](./skills/engineering/stone-commit/SKILL.md), [stone-merge](./skills/engineering/stone-merge/SKILL.md), [stone-promote-settings](./skills/engineering/stone-promote-settings/SKILL.md)

**productivity/** — [annotate-wikilinks](./skills/productivity/annotate-wikilinks/SKILL.md), [obsidian-quick-capture](./skills/productivity/obsidian-quick-capture/SKILL.md), [stone-ai-sniff-test](./skills/productivity/stone-ai-sniff-test/SKILL.md), [stone-client-report](./skills/productivity/stone-client-report/SKILL.md), [summarize-transcript](./skills/productivity/summarize-transcript/SKILL.md)

**personal/** — [stone-journal](./skills/personal/stone-journal/SKILL.md), [stone-journal-status](./skills/personal/stone-journal-status/SKILL.md)

The generic persona skills (`voice`, `email`, `define-voice`) and their tooling are
parked on the `feat/voice-personas` branch for future re-integration.

## Versioning

The pack is versioned with [SemVer](https://semver.org). The canonical number
lives in [`.claude-plugin/plugin.json`](./.claude-plugin/plugin.json); every
release tag (`vMAJOR.MINOR.PATCH`) on `main` matches it, and each is published as
a [GitHub Release](https://github.com/stonematt/stonematt-skills/releases). See
[`CHANGELOG.md`](./CHANGELOG.md) for what changed.

**Am I on the latest?**

```bash
./scripts/check-latest.sh
```

Compares your installed version against the newest release (curl only — no `gh`
or `jq` needed). Works for plugin-marketplace installs and repo clones. The
`npx skills add` path copies individual skill dirs without the pack manifest, so
it has no local anchor yet — per-skill frontmatter stamping is the planned
follow-up. claude.ai zips carry a `VERSION` file at the zip root.

**Cutting a release** (maintainer): bump `version` in `plugin.json` and add a
`CHANGELOG.md` section on the dev→main release PR, then once it lands on `main`:

```bash
./scripts/release.sh            # tag + push + GitHub Release; --dry-run to preview
```

It refuses unless run from a clean `main`, the tag is new, and the CHANGELOG has
a matching section — so the version number, the tag, and the release never drift.

## Repository conventions

- See [`CLAUDE.md`](./CLAUDE.md) for agent skill configuration (issue tracker, triage labels, domain docs)
- See [`GLOSSARY.md`](./GLOSSARY.md) for the project's vocabulary
- See [`docs/adr/`](./docs/adr/) for architectural decisions

## Test

Run the lightweight pre-merge gate before merging to `main`:

```bash
./scripts/test.sh
```

This validates skill naming/index consistency, the claude.ai zip smoke test, the
release-script guards, and each mod under `skills/` (`claude plugin validate` and
`claude plugin test`; skipped where the `claude` CLI is not installed).

CI runs it on every pull request and on pushes to `dev` and `main`. CI has no
`claude` CLI, so the mod checks run only locally: enable the pre-push hook once
per clone with

```bash
git config core.hooksPath .githooks
```

## License

MIT — see [`LICENSE`](./LICENSE).
