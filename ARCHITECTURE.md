# Architecture: vstack

> Last verified against code: 2026-12-28 (the same hooks run in Codex through a Codex manifest)

## Purpose

Victor's agent skills for Claude Code, also installable in Codex. It began as a fork of pstack (cursor/plugins@bf0c7cd, MIT, listed in NOTICE.md) and is now one rulebook: every session loads `vstack-mode`, enforced by a SessionStart and Stop hook, or Victor types `/vstack-mode`, and the session loads it and nothing else. `vstack-mode` holds the process rules, the index of principles, playbooks, and skills, and the list of Victor's own tools to reach for first. The context-* skills are Victor's project context layer: decisions, constraints, and docs recorded as Git-tracked Rooms under each repo's `.vibehub/`.

## Diagram

```mermaid
flowchart LR
  install[install.sh] -->|symlinks| skills[skills/]
  install -->|links repo| home[~/.claude/vstack]
  install -->|symlinks| agents[agents/]
  install -->|registers hooks| settings[(~/.claude/settings.json)]
  plugin[.claude-plugin manifest] -->|loads| skills
  plugin -->|loads| agents
  plugin -->|hooks/hooks.json| hook
  plugin -->|link-root.sh links| home
  codexplugin[.codex-plugin manifest] -->|loads| skills
  codexplugin -->|codex/hooks.json, --codex| gate
  codexplugin -->|codex/hooks.json, --codex| guard
  victor[Victor] -->|/vstack-mode, /vstack-refresh| mode[vstack-mode]
  mode --> playbooks[vstack-mode/playbooks]
  mode --> principles[principle-* leaves]
  mode --> tools[Victor's tools: factory, victor-ui, artifact-index]
  settings --> hook[hooks/arch-map-check.sh]
  settings --> gate[hooks/vstack-mode-gate.sh]
  settings --> guard[hooks/acceptance-guard.sh]
  gate -.->|requires| mode
  guard -.->|locks| acc[(repo tests/acceptance)]
  hook -.->|points to| template[templates/ARCHITECTURE.md]
  lint[scripts/lint.mjs] -.->|checks| skills
  ci[.github/workflows/ci.yml] --> lint
  mappage[scripts/map-page.mjs] -.->|renders| archmd[ARCHITECTURE.md as an artifact page]
  mode --> ctx[context-* skills]
  ctx --> vh[context-core/scripts/vh.mjs]
  vh --> rooms[(repo .vibehub/rooms)]
```

## Components

| Name | Path | Owns | Level | Why this level | Room |
|---|---|---|---|---|---|
| vstack-mode | skills/vstack-mode | the one rulebook: process sizing, when to ask, the index, Victor's tools | module | — | — |
| playbooks | skills/vstack-mode/playbooks, scripts | step lists for large tasks and their helper scripts | module | — | — |
| principles | skills/principle-* | one rule each, read on trigger | module | — | — |
| workflow skills | skills/architect, how, why, interrogate, and the rest | one job each, read on trigger | module | — | — |
| agents | agents/ | vstack-agent and comment-sicko subagents | module | — | — |
| vstack-refresh | skills/vstack-refresh | `/vstack-refresh`: pull the checkout and rerun install.sh, or update the plugin, then reread vstack-mode | module | — | — |
| housekeep | skills/housekeep | `/housekeep` branch-health command | module | — | — |
| automate-me | skills/automate-me | mining sessions and proposing rule changes as issues | module | — | — |
| arch-map-check | hooks/arch-map-check.sh | blocking commits that reshape a repo with a map and leave the map alone | module | — | — |
| vstack-mode-gate | hooks/vstack-mode-gate.sh | telling each session to load vstack-mode, and blocking a turn's end until it has | module | — | — |
| acceptance-guard | hooks/acceptance-guard.sh | blocking agent edits to acceptance tests already in HEAD | module | — | — |
| templates | templates/ | ARCHITECTURE.md skeleton, issue templates, REVIEW.md, the acceptance-guard CI workflow | module | — | — |
| context layer | skills/context-* | recording and reading project context in `.vibehub/rooms/` | module | — | — |
| lint | scripts/lint.mjs | failing on references, frontmatter, the mode's line budget, and NOTICE | module | — | — |
| map page | scripts/map-page.mjs | rendering a repo's ARCHITECTURE.md as the HTML page published as its map artifact | module | — | — |
| CI | .github/workflows/ci.yml | running the lint and the script tests on every PR | module | — | — |
| plugin | .claude-plugin/, hooks/hooks.json, hooks/link-root.sh | the plugin manifest, its one-plugin marketplace, plugin hooks, and linking `~/.claude/vstack` to the plugin's files | module | — | — |
| codex plugin | .codex-plugin/, codex/hooks.json | the Codex manifest and hook list: the same scripts run with `--codex`, no matchers (each script checks the tool name), and no link-root | module | — | — |
| installer | install.sh | symlinks, stale-link cleanup, registering arch-map-check, the mode gate, and the acceptance guard, removing the old session hooks | module | — | — |

## Key flows

- **Turning the mode on:** a task starts, or Victor types `/vstack-mode` → agent reads vstack-mode → principles, playbooks, and skills read on trigger. `/vstack-refresh` pulls the checkout first and rereads it.
- **Merge:** merge cleanup → agent lists context candidates → Victor confirms → context-record → `vh context put` → `.vibehub/rooms/<room>/` committed.
- **Design complaint:** Victor calls a UI ugly or AI-ish (in any repo) → agent appends to `skills/principle-design-floor/log.md` in vstack → a repeat with no floor line becomes a merge-time candidate → Victor confirms → the line joins the floor table.
- **Unattended run:** show-me-your-work → `log.sh <task-slug>` → `.vibehub/runs/<date>-<task-slug>.tsv`, committed with the work → `vh context page` shows the ten newest → Victor confirms what was settled → context-record.
- **Learning:** Victor runs automate-me → it mines `~/.claude/projects` → at most three `proposed` issues, each a code change, a check, or a prose rule, in the repo the change goes in → Victor approves → it lands.
- **Pull request:** CI runs `node scripts/lint.mjs`, the playbook script tests, and the context layer test. A red check blocks the merge.
- **Session:** SessionStart → vstack-mode-gate.sh prints the load instruction → Stop → the gate exits 2 until the transcript shows vstack-mode loaded, three tries at most.
- **PR review:** opening-a-pr → a fresh subagent reviews the diff against the repo's REVIEW.md → a second subagent checks each finding → valid ones fixed, the rest listed in the PR. acceptance-guard.sh blocks local edits to committed acceptance tests, and templates/acceptance-guard.yml holds the same line in CI for cloud threads.
- **Codex session:** SessionStart → `vstack-mode-gate.sh --codex` names the SKILL.md file to read → Stop → the gate passes once a Codex tool call has read it. `acceptance-guard.sh --codex` blocks an `apply_patch` that updates, deletes, or moves onto a locked test.
- **Agent commit:** Claude Code PreToolUse → arch-map-check.sh → exit 2 with a message if the repo has an ARCHITECTURE.md and the structure changed without it.

## Boundaries and invariants

- Skills that came from pstack keep its MIT license and notice (`LICENSES/pstack-MIT.txt`, `NOTICE.md`). Nothing syncs from upstream.
- One mode. No file tells an agent to read a second rulebook or to resolve conflicts between two.
- A decision lives in one file. New rules go into the file that already covers the topic before a new file is added.
- `install.sh` never deletes a real file. It moves anything it replaces into `~/.claude/vstack-backup/<time>/`, and removes only its own dangling links.
- `install.sh` is idempotent. Rerunning it adds nothing twice.
- A Codex plugin copy never owns `~/.claude/vstack`; link-root exits when it runs from a Codex cache. So in Codex the `~/.claude/vstack/...` paths resolve only where a Claude install or a checkout made the link.
- One install per machine: the link install or the plugin. `install.sh --plugin` removes only what the link install made.
- Every rule names vstack files through `~/.claude/vstack/...` or a path relative to the skill file, never `~/.claude/skills/`, so the same text works from a checkout and from the plugin.
- In repos Victor doesn't own, and in his repos without an ARCHITECTURE.md, the hook does nothing.
- The context layer never loads or writes VibeHub Tickets, Goals, Epics, Evidence, or Outcomes; their files in a repo stay untouched.
- A rule that a script can check lives in `scripts/lint.mjs`, not only in prose. Each lint failure names the fix.
- arch-map-check ignores `.vibehub/`, so recording context never counts as a structural change.

## External dependencies

| Name | Used by | Adapter |
|---|---|---|
| Claude Code hooks | arch-map-check | `~/.claude/settings.json` |
| GitHub via `gh` | housekeep, proposals-become-issues, automate-me | `gh` CLI |
| Node.js | context layer, playbook scripts | `node`, no packages for `vh.mjs` |
| victor-ui MCP | principle-ui-from-victor-ui | user-scope HTTP server `victor-ui` in `~/.claude.json`; access code never in this repo |
| tool factory | vstack-mode, principle-build-the-lever | `factory` CLI on PATH; the `writing-style` skill arrives through `factory link writing-style --global` |
| artifact-index MCP | vstack-mode | user-scope HTTP server `artifact-index` in `~/.claude.json`; access code never in this repo |
