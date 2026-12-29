#!/bin/bash
# Claude Code PreToolUse and PostToolUse hook. Locks committed acceptance tests: files under a tests/acceptance/ folder
# that are in HEAD, in Victor's repos (origin under V1ctor2182, or no remote). New, uncommitted tests stay free to change.
# PreToolUse Edit, Write, MultiEdit, NotebookEdit: blocked when the target file is in HEAD.
# PreToolUse Bash: blocked when the command adds the acceptance-change-approved label, which only Victor adds.
# PreToolUse + PostToolUse Bash: a snapshot before and a diff after catch any shell command (rm, sed, python, ...) that
# changed or deleted a locked test, and tell the agent to restore it. A test Victor already changed by hand is left alone.
# Unlocked for a session when Victor writes "unlock acceptance" or "解锁验收测试".
# Exit 2 blocks (Pre) or reports to the agent (Post). CI backs this with templates/acceptance-guard.yml, since cloud threads skip hooks.
# A loose copy (in ~/.claude/hooks) steps aside for the plugin or a checkout, and a plugin copy steps aside for a checkout, so it never runs twice.
# Two plugin copies never step aside for each other: the desktop app and the CLI each keep one, and either can own the link.
# --codex: run from Codex (codex/hooks.json), which never steps aside, since no Claude copy runs there. Codex edits files with
# apply_patch: PreToolUse blocks a patch that adds over, updates, deletes, or moves onto a locked test.
set -u
codex=""; [ "${1:-}" = "--codex" ] && codex=1

self_dir="$(cd "$(dirname "$0")" && pwd -P)"
plugin_copy="$HOME/.claude/vstack/hooks/acceptance-guard.sh"
if [ -z "$codex" ] && [ -f "$plugin_copy" ] && [ "$(cd "$(dirname "$plugin_copy")" && pwd -P)" != "$self_dir" ]; then
  { [ -f "$self_dir/../skills/vstack-mode/SKILL.md" ] && [ ! -e "$HOME/.claude/vstack/.git" ]; } || exit 0
fi
command -v jq >/dev/null 2>&1 || exit 0

input="$(cat)"
field() { printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null; }
event="$(field .hook_event_name)"
tool="$(field .tool_name)"
cwd="$(field .cwd)"
transcript="$(field .transcript_path)"
msg="acceptance-guard: committed acceptance tests are locked. Victor reviews and changes them, not the agent. If one is wrong, stop and tell Victor which test and why."

victors_repo() {
  local origin
  origin="$(git -C "$1" remote get-url origin 2>/dev/null || true)"
  [ -z "$origin" ] && return 0
  case "$origin" in *github.com[:/]V1ctor2182/*) return 0 ;; esac
  return 1
}
unlocked() {
  [ -f "$transcript" ] || return 1
  if [ -n "$codex" ]; then
    jq -r 'select(.type == "response_item" and .payload.role == "user") | .payload.content[]? | select(.type == "input_text") | .text |
      select(startswith("# AGENTS.md") or startswith("<") | not)' "$transcript" 2>/dev/null | grep -Eiq 'unlock (the )?acceptance|解锁验收'
    return
  fi
  jq -r 'select(.type == "user") | .message.content | if type == "string" then . else (map(select(.type == "text") | .text) | join(" ")) end' "$transcript" 2>/dev/null |
    grep -Eiq 'unlock (the )?acceptance|解锁验收'
}
# Locked tests in the repo at $1 that differ from HEAD in the working tree, one path per line.
dirty_locked() {
  git -C "$1" diff -z --no-renames --name-only --diff-filter=MDT HEAD -- 2>/dev/null | tr '\0' '\n' | grep -E '(^|/)tests/acceptance/' || true
}

# The repo-relative path of a locked test that $1 names, or nothing when it is not one.
locked_path() {
  local path="$1" dir top real rel
  case "$path" in */tests/acceptance/* | tests/acceptance/*) ;; *) return 0 ;; esac
  case "$path" in /*) ;; *) path="$cwd/$path" ;; esac
  dir="$(dirname "$path")"
  while [ ! -d "$dir" ]; do dir="$(dirname "$dir")"; done
  top="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || return 0
  victors_repo "$top" || return 0
  top="$(cd "$top" && pwd -P)"
  real="$(cd "$dir" && pwd -P)/${path#"$dir"/}"
  rel="${real#"$top"/}"
  git -C "$top" cat-file -e "HEAD:$rel" 2>/dev/null && printf '%s\n' "$rel"
  return 0
}

case "$tool" in
  Edit | Write | MultiEdit | NotebookEdit)
    [ "$event" = "PreToolUse" ] || exit 0
    rel="$(locked_path "$(field '.tool_input.file_path // .tool_input.notebook_path')")"
    [ -n "$rel" ] || exit 0
    unlocked && exit 0
    echo "$msg ($rel is in HEAD.)" >&2
    exit 2
    ;;
  apply_patch)
    [ "$event" = "PreToolUse" ] || exit 0
    hits=""
    while IFS= read -r target; do
      [ -n "$target" ] || continue
      rel="$(locked_path "$target")"
      [ -n "$rel" ] && hits="$hits $rel"
    done <<EOF
$(field '.tool_input.command // .tool_input.input // .tool_input.patch' | sed -nE 's/^\*\*\* (Add File|Update File|Delete File|Move to): (.*[^[:space:]])[[:space:]]*$/\2/p')
EOF
    [ -n "$hits" ] || exit 0
    unlocked && exit 0
    echo "$msg (In HEAD:$hits.)" >&2
    exit 2
    ;;
  Bash)
    top="$(git -C "${cwd:-.}" rev-parse --show-toplevel 2>/dev/null)" || exit 0
    victors_repo "$top" || exit 0
    id="$(field .tool_use_id)"
    # Each copy keeps its own snapshot. With a shared one, the first copy deletes it and the second blames the command for Victor's edits.
    snap="${TMPDIR:-/tmp}/acceptance-guard-$(printf '%s' "$self_dir" | cksum | cut -d' ' -f1)-$(printf '%s' "${id:-none}" | tr -c 'A-Za-z0-9_-' '_')"
    if [ "$event" = "PreToolUse" ]; then
      if field .tool_input.command | grep -q 'acceptance-change-approved'; then
        echo "acceptance-guard: only Victor adds or names the acceptance-change-approved label." >&2
        exit 2
      fi
      dirty_locked "$top" > "$snap" 2>/dev/null || true
      exit 0
    fi
    [ "$event" = "PostToolUse" ] || exit 0
    before="$(cat "$snap" 2>/dev/null || true)"
    rm -f "$snap"
    new="$(dirty_locked "$top" | grep -vxF -f <(printf '%s\n' "$before") || true)"
    [ -z "$new" ] && exit 0
    unlocked && exit 0
    {
      echo "$msg That command changed or deleted locked tests:"
      printf '%s\n' "$new" | sed 's/^/  /'
      echo "Restore them now: git -C \"$top\" checkout HEAD -- <each path above>"
    } >&2
    exit 2
    ;;
esac
exit 0
