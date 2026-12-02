---
name: vstack-refresh
description: "Pulls the latest vstack into the local install and makes the current session reread vstack-mode, so a session opened before a vstack change follows the new rules. Run when Victor types /vstack-refresh, or says the session is on old vstack rules."
disable-model-invocation: true
---

# vstack refresh

The SessionStart hook loads vstack-mode once, when the session opens. A rule merged after that does not reach the session. This skill brings the install up to date and reloads the rules in place, with no new session.

## 1. Update the checkout

The install links `~/.claude/vstack` to the vstack checkout. Every skill in `~/.claude/skills/` is a link into the same checkout, so updating the checkout updates the skills.

```sh
repo="$(readlink ~/.claude/vstack)"
git -C "$repo" fetch --prune origin
git -C "$repo" rev-parse --abbrev-ref HEAD
git -C "$repo" rev-parse --short HEAD
git -C "$repo" rev-list --left-right --count HEAD...origin/main
```

Write down the short hash as the old commit. Then pick one case.

- On `main` and behind `origin/main` with nothing ahead. Run `git -C "$repo" pull --ff-only`. Uncommitted changes stay. If git refuses because one of them would be overwritten, stop and tell Victor which file.
- On `main` and level with `origin/main`. Nothing to pull. Go to step 3.
- On another branch, or `main` has commits that `origin/main` does not. Do not pull, switch branches, or reset. Tell Victor the branch and the counts, and go to step 3 with the rules as they are on disk.

## 2. Rerun the install

```sh
"$repo/install.sh"
```

`install.sh` is safe to rerun. It links skills and agents the pull added, removes links to ones it dropped, and registers any new hook. Report any tool its check prints as missing.

## 3. Reread the rules

Read these in full, even if this session read them before. The new text replaces every earlier copy in this session.

1. `~/.claude/vstack/hooks/session.md`, the text the SessionStart hook prints.
2. `~/.claude/skills/vstack-mode/SKILL.md`.
3. Each principle, playbook, or skill this session is applying to its current task.

## 4. Report

Reply to Victor with:

- The old and the new commit, or "already up to date".
- The rule files that changed, from `git -C "$repo" diff --stat <old>..HEAD -- skills hooks agents`.
- Each change that alters what this session does next on its current task, and the change it makes. Say so when no change does.

Some changes may still need a new session. Name them when the diff has them.

- An agent the pull added. Claude Code reads the agent list when a session opens.
- A hook that `install.sh` added to `~/.claude/settings.json`. Claude Code reads hook settings when a session opens. A change inside an existing hook script works at once, because the script runs fresh each time.
- A skill the pull added. If `/` does not list it, it shows in a new session. This session can still read its file by path.
