# Review instructions

Failure in this repo means an agent in any of Victor's sessions gets stuck or follows a wrong rule: a hook that blocks every turn or every edit, a hook that errors instead of exiting 0 or 2, or a rule that points to a file, skill, or step that does not exist. That's always Important.

- A claim about behavior needs a file and a line as evidence. A finding without one is dropped.
- If a bug is part of a pattern, say so and list every place, so each one gets fixed.
- When a hook in `hooks/` changes, check that it exits 0 on input it does not handle, that a missing `jq`, transcript, or git repo lets the session go on, and that `hooks/hooks.json` and `install.sh` register it the same way.
- When `skills/vstack-mode/SKILL.md` or a playbook renumbers steps, check every rule that cites a step by number.
- A modified or deleted file under `tests/acceptance/` is Important unless the PR says Victor approved it. New files there are expected.
- Skip what CI already checks: `scripts/lint.mjs` (references, frontmatter, the mode's line budget, NOTICE) and the script tests.
- Style and naming are a Nit. Report five Nits at most.

Each finding: severity (Important or Nit), file and line, what goes wrong, and the input or state that makes it go wrong.
