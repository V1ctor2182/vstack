---
name: vstack-refresh
description: "Pulls the latest vstack into the local install and makes the current session reread vstack-mode, so a session that read vstack-mode before a vstack change follows the new rules. Run when Victor types /vstack-refresh."
disable-model-invocation: true
---

# vstack refresh

`/vstack-mode` loads the rules once, when Victor types it. A rule merged after that does not reach the session. This skill brings the install up to date and reloads the rules in place, with no new session. In a session where vstack-mode was off, it also turns the mode on.

## 1. Find the install

`~/.claude/vstack` is the stable path to the vstack files. `install.sh` links it to a checkout. The plugin's session-start hook links it to the plugin's files.

```sh
repo="$(readlink ~/.claude/vstack)"
if [ -e "$repo/.git" ]; then echo checkout; else echo plugin; fi
```

## 2a. Checkout: pull and rerun the install

```sh
git -C "$repo" fetch --prune origin
git -C "$repo" rev-parse --abbrev-ref HEAD
git -C "$repo" rev-parse --short HEAD
git -C "$repo" rev-list --left-right --count HEAD...origin/main
```

Write down the short hash as the old commit. Then pick one case.

- On `main` and behind `origin/main` with nothing ahead. Run `git -C "$repo" pull --ff-only`. Uncommitted changes stay. If git refuses because one of them would be overwritten, stop and tell Victor which file.
- On `main` and level with `origin/main`. Nothing to pull. Go to step 3.
- On another branch, or `main` has commits that `origin/main` does not. Do not pull, switch branches, or reset. Tell Victor the branch and the counts, and go to step 3 with the rules as they are on disk.

Then run `"$repo/install.sh"`. It is safe to rerun. It links skills and agents the pull added, removes links to ones it dropped, and changes hook registrations to match the repo. Report any tool its check prints as missing.

## 2b. Plugin: update the plugin

The plugin carries no version, so each commit on `main` is a new one. Write down the old version, the last folder of `$repo`. Then:

```sh
claude plugin marketplace update vstack
claude plugin update vstack@vstack
```

When it reports a new version, point the stable path at it, and use that folder as `$repo` from here on:

```sh
new="$(dirname "$repo")/<new version>"
ln -sfn "$new" ~/.claude/vstack && repo="$new"
```

If the update fails, or says the plugin is managed by the account, the plugin syncs from GitHub when a session starts. Tell Victor a new session gets the latest, and go to step 3 with the files this session has.

## 3. Reread the rules

Read these in full, even if this session read them before. The new text replaces every earlier copy in this session.

1. `$repo/skills/vstack-mode/SKILL.md`.
2. Each principle, playbook, or skill this session is applying to its current task.

## 4. Report

Reply to Victor with:

- The old and the new commit, or "already up to date".
- The rule files that changed. For a checkout, from `git -C "$repo" diff --stat <old>..HEAD -- skills hooks agents`. For the plugin, from `diff -rq <old folder> <new folder>` while the old folder still exists, or else from `gh api repos/V1ctor2182/vstack/compare/<old>...main`.
- Each change that alters what this session does next on its current task, and the change it makes. Say so when no change does.

Some changes may still need a new session. Name them when the diff has them.

- An agent the pull added. Claude Code reads the agent list when a session opens.
- A hook that `install.sh` added to or removed from `~/.claude/settings.json`, or that the plugin's `hooks/hooks.json` changed. Claude Code reads hook settings when a session opens. A change inside an existing hook script works at once, because the script runs fresh each time.
- A skill the pull added. If `/` does not list it, it shows in a new session. This session can still read its file by path.
