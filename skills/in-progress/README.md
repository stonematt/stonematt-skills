# skills/in-progress

Drafts not yet ready to ship. Excluded from `plugin.json` and `link-skills.sh`.

| Skill | What it does |
|---|---|
| `annotate-wikilinks` | Apply first-mention `[[wikilinks]]` to markdown from an Obsidian vault's people, orgs and projects, plus ghost links for new proper nouns. Configurable per vault. |
| `stone-adopt-pocock` | Adopt the Pocock skill suite into a repo — preflight, role binding, workbench. |
| `product-lead` | Hold where each initiative in one product repo stands on the ask-matt ladder, name the next move, convene a panel of reviewer personas, and flag architecture drift. |
| `orchestrator` | Thin keep-alive session for one push: spawns the product lead, release manager or swarm as their own sessions, relays Matt's words, relaunches any that die. |
| `release-manager` | Carry one release from the goal PR on the integration branch to production verified and the spec closed: a ledger issue, dispatched sessions, and the merges kept in its own session. Does no build work. |
| `bse-monitor` | Watch a repo for ready BSEs and land each through a fresh subagent. User-invoked only. |
| `swarm` | Land a whole issue queue unattended: file-fenced lanes of agents in parallel, each lane running the repo's `implement` verb serially. |
| `swarm-console` | Watch a swarm in flight, or replay a finished one, in a local browser console: lanes by stage, what needs you, a heartbeat per agent. |
| `stone-retro` | Run the upstream `retro` skill with the house sources (earlier retros, the merge run log) and file its candidates in the retro notes and each skill's feedback file. User-invoked only. |
| `swarm-board` | A mod, not a skill: one row per active swarm above the prompt of any session in the repo, with its goal, lanes done and running, and the lanes that need you or have stalled. See its [README](./swarm-board/README.md). |

The `stone-` prefix is a convention for names likely to collide, not a rule
([ADR-0004](../../docs/adr/0004-namespace-is-a-convention.md)). Distinctive names like `swarm`
can be promoted bare.
