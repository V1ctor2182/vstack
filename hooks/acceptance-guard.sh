#!/bin/bash
# Claude Code PreToolUse hook. Locks committed acceptance tests: any file under a tests/acceptance/ folder
# that already exists in HEAD. The agent may write new acceptance tests, but not change or delete ones that are committed.
# Edit, Write, MultiEdit, NotebookEdit: blocked when the target file is in HEAD.
# Bash: blocked when the command names tests/acceptance/ and writes, moves, or deletes files.
# Exit 2 blocks; stderr goes to the agent. CI backs this with templates/acceptance-guard.yml, since cloud threads skip hooks.
# A copy outside the plugin (in ~/.claude/hooks) steps aside when the plugin ships this file, so it never runs twice.
set -u

self_dir="$(cd "$(dirname "$0")" && pwd -P)"
plugin_copy="$HOME/.claude/vstack/hooks/acceptance-guard.sh"
if [ -f "$plugin_copy" ] && [ "$(cd "$(dirname "$plugin_copy")" && pwd -P)" != "$self_dir" ]; then exit 0; fi
command -v jq >/dev/null 2>&1 || exit 0

input="$(cat)"
tool="$(printf '%s' "$input" | jq -r '.tool_name // empty')"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
msg="acceptance-guard: committed acceptance tests are locked. Victor reviews and changes them, not the agent. If one is wrong, stop and tell Victor which test and why."

case "$tool" in
  Edit | Write | MultiEdit | NotebookEdit)
    path="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')"
    case "$path" in */tests/acceptance/* | tests/acceptance/*) ;; *) exit 0 ;; esac
    case "$path" in /*) ;; *) path="$cwd/$path" ;; esac
    dir="$(dirname "$path")"
    while [ ! -d "$dir" ]; do dir="$(dirname "$dir")"; done
    top="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || exit 0
    top="$(cd "$top" && pwd -P)"
    real="$(cd "$dir" && pwd -P)/${path#"$(dirname "$path")"/}"
    rel="${real#"$top"/}"
    git -C "$top" cat-file -e "HEAD:$rel" 2>/dev/null || exit 0
    echo "$msg ($rel is in HEAD.)" >&2
    exit 2
    ;;
  Bash)
    cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
    printf '%s' "$cmd" | grep -q 'tests/acceptance' || exit 0
    # Check each simple command on its own, so `git checkout -b x && npm test tests/acceptance` stays allowed.
    if printf '%s\n' "$cmd" | tr ';&|' '\n\n\n' | grep 'tests/acceptance' |
      grep -Eq '^[[:space:]]*(sudo[[:space:]]+)?(rm|mv|cp|truncate|tee|git[[:space:]]+(rm|mv|checkout|restore|stash))[[:space:]]|(sed|perl)[[:space:]]+-[a-zA-Z]*i|>[[:space:]]*[^&[:space:]]*tests/acceptance'; then
      echo "$msg Write a new test file with the Write tool instead." >&2
      exit 2
    fi
    ;;
esac
exit 0
