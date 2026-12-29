# vstack

Victor's agent skills for Claude Code. vstack began as a layer on [pstack](https://github.com/cursor/plugins/tree/main/pstack) and is now its own rulebook (see `NOTICE.md`, MIT). An agent loads one file, `vstack-mode`, at the start of every task, unless Victor says not to use vstack. Victor can also type `/vstack-mode`. It sizes the process to the task, says when to ask, and indexes the principles, playbooks, and skills.

## Install

There are two ways in. Use one per machine, because a machine with both loads every skill twice.

**As a plugin, for cloud sessions and any machine without a checkout.** Add the marketplace `V1ctor2182/vstack` once at [claude.ai/customize/plugins](https://claude.ai/customize/plugins) (Add → Add marketplace), then install `vstack` from it. Every Claude Code session signed in to the account, cloud or local, syncs it at start. From a terminal instead:

```bash
claude plugin marketplace add V1ctor2182/vstack
claude plugin install vstack@vstack
```

The plugin carries every skill, both agents, and its hooks: arch-map-check, vstack-mode-gate, acceptance-guard, and a session-start hook that links `~/.claude/vstack` to the plugin's files, the stable path the rules use. Commands work bare (`/vstack-mode`) or namespaced (`/vstack:vstack-mode`). `plugin.json` sets no version, so each commit on `main` is a new version.

**In Codex.** The same repo is a Codex plugin (`.codex-plugin/plugin.json`). It brings every skill and the gate, acceptance-guard, and arch-map-check hooks from `codex/hooks.json`; the agents and link-root stay Claude-only.

```bash
codex plugin marketplace add V1ctor2182/vstack
codex plugin add vstack@vstack
```

Codex skips a plugin's hooks until they are trusted: run `/hooks` once in the Codex TUI. Codex has no Skill tool, so the gate counts reading `skills/vstack-mode/SKILL.md`, or a `$vstack-mode` mention, as loading it. The unlock phrase works the same. Many rules name files through `~/.claude/vstack/...`, which only a Claude install or `./install.sh` creates, so a Codex-only machine also needs a checkout linked there: `ln -sfn <checkout> ~/.claude/vstack`.

**From a checkout, on the Mac.**

```bash
./install.sh
```

The script symlinks every skill into `~/.claude/skills/` and every agent into `~/.claude/agents/`, removes its own links to skills it no longer has, and registers the same hooks. Edits to the checkout take effect at once. When the same machine also gets the plugin, for example synced from the claude.ai account, run `./install.sh --plugin`: it removes the links, `~/.claude/vstack`, and the hook entries it made, and leaves the plugin in charge. `./install.sh --check` warns when both are present.

Either way, every session loads vstack-mode. A SessionStart hook tells the agent to load it, and a Stop hook (`hooks/vstack-mode-gate.sh`) blocks the end of a turn until the transcript shows it loaded, at most three times per session. Victor turns it off for a session by writing "no vstack" or "不用 vstack", or with `VSTACK_GATE=off`. A second hook, `hooks/acceptance-guard.sh`, blocks the agent from changing acceptance tests already committed under `tests/acceptance/` in Victor's repos, and reports any shell command that did. Victor unlocks them for a session with "unlock acceptance" or "解锁验收测试". A session that already read vstack-mode does not see a later vstack change until you type `/vstack-refresh`, which pulls a checkout or updates the plugin. `vstack-mode` also points to Victor's own tools: the tool factory (`factory`, `writing-style`), victor-ui, Nomi, and artifact-index. Neither install brings those. `./install.sh --check` checks them and prints the fix for each one that is missing.

## Skills

The skills that came from pstack are listed in `NOTICE.md`. vstack's own:

| Skill | Applies when |
|---|---|
| `vstack-mode` | At the start of every task, unless Victor says not to use vstack, or when he types `/vstack-mode`. The one rulebook: process sizing, when to ask, Victor's tools, and the index of principles, playbooks, and skills. |
| `principle-earn-every-test` | Adding, expanding, or editing a test. Write the fewest tests that catch real bugs. |
| `principle-proposals-become-issues` | Proposing work outside the current change. File a `proposed` issue. Only `approved` issues are real work. |
| `principle-keep-the-architecture-map` | A repo that has an `ARCHITECTURE.md`. Keep it matching the code, updated in the same change. |
| `principle-commit-and-merge-cadence` | Starting a task, committing, pushing, branching, stacking, merging. Where to work, when each step happens, and what must hold before a merge. |
| `principle-grow-boundaries-on-demand` | Adding an abstraction, layer, module, or service. Modules first, abstract on the second use, split services only for a named reason. |
| `principle-ui-from-victor-ui` | Writing a new UI component or screen. Start from Victor's gallery (victor-ui MCP) and his saved references (Nomi MCP), adapt, verify the render. |
| `principle-design-floor` | Building or showing any UI. Nine things Victor never wants to see, a screenshot check before showing, and a complaint log that grows the floor. |
| `principle-secrets-in-doppler-setup-by-cli` | Touching a credential or setting up a service. Secrets live only in Doppler, never in `.env` files. Agents run setup CLIs themselves; when Victor must act he gets one script he pastes once. |
| `context-query` | Before working in a repo with `.vibehub/`, and for why-questions. Reads recorded context from its Rooms. |
| `context-record` | Victor says 记一下, or confirms merge-time candidates. Writes one claim per document into the owning Room. |
| `context-setup`, `context-rooms`, `context-migrate` | Setting up `.vibehub/` (shared, committed), building the Room tree, upgrading an old format. |
| `context-core` | Not invoked. The `vh.mjs` helper and schemas, copied from [VibeHub](https://github.com/VW-ai/vibehub-plugin) `fe01e819` (Apache-2.0), context layer only. |
| `housekeep` | When you type `/housekeep`, or at the start of a task when the repo shows a signal listed in `principle-commit-and-merge-cadence` (then only its no-OK actions). Frees disk when it runs low. Audits branches, worktrees, and PRs in the current repo, sorts uncommitted work into pushed branches once you confirm, fixes what is safe, reports the rest. |
| `vstack-refresh` | When you type `/vstack-refresh` in a session that read vstack-mode before a vstack change. Pulls `main` into the vstack checkout when it can fast-forward, reruns `install.sh`, and has the session reread `vstack-mode` and report which rules changed. |

## Checks

`node scripts/lint.mjs` fails when a skill or playbook names a skill, section, or file that does not exist, when frontmatter `name` differs from the folder, when `vstack-mode` passes 150 lines, and when a skill is in no index. CI runs it with the script tests on every pull request.

Each rule a check enforces. A rule not in this table is prose only, so nothing fails when an agent skips it. When an agent repeats a prose-only mistake, add a row here rather than more words (**correct**).

| Rule | Enforced by |
|---|---|
| Every skill, playbook, section, and link a file names exists | `scripts/lint.mjs` |
| Frontmatter `name` matches the folder | `scripts/lint.mjs` |
| `vstack-mode` stays within 150 lines | `scripts/lint.mjs` |
| Every skill is in an index | `scripts/lint.mjs` |
| A commit that reshapes a repo with an `ARCHITECTURE.md` updates it | `hooks/arch-map-check.sh` |
| Every session loads vstack-mode | `hooks/vstack-mode-gate.sh` |
| The agent never changes a committed acceptance test | `hooks/acceptance-guard.sh`, `templates/acceptance-guard.yml` in CI |
| Plugin hooks quote `${CLAUDE_PLUGIN_ROOT}`, so they run from a path with a space | `scripts/lint.mjs`, `tests/acceptance/plugin-hooks.sh` |
| Two plugin copies on one machine never switch each other's hooks off | `tests/acceptance/plugin-hooks.sh`, `tests/acceptance/plugin-acceptance-guard.sh` |
| Playbook helper scripts behave as tested | CI |
| Design floor lines 4, 6, 7, and 8: clipping, dead black, contrast, emoji as icons | `ui-floor` atom in the tool factory |

## Hooks and templates

- `hooks/arch-map-check.sh`. Claude Code `PreToolUse` hook that `install.sh` registers, or the plugin's `hooks/hooks.json`. In Victor's repos that have an `ARCHITECTURE.md`, it blocks an agent's `git commit` that changes the project's structure without touching it. A commit can pass with the trailer `Arch-Map: unchanged — <reason>`.
- `templates/ARCHITECTURE.md`. The starting point for every project's architecture map.
- `templates/issues/`. The `type:feature` and `type:bug` issue bodies, and the plan comment posted before code.

- `hooks/link-root.sh`. The plugin's `SessionStart` hook. Links `~/.claude/vstack` to the plugin's files, and leaves a link to a git checkout alone.

`install.sh` links this repo to `~/.claude/vstack`, and the plugin links its own files there, so rules and hooks have one stable path.

## Issues

Agents file proposals here with the `proposed` label. Add `approved` to green-light one.
