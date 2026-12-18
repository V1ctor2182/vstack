#!/bin/bash
# Claude Code SessionStart and Stop hook. Makes every session load vstack-mode.
# SessionStart: tells the agent to load the vstack-mode skill before it does anything else.
# Stop: blocks the end of a turn (exit 2) while the transcript shows no load of vstack-mode.
# It blocks at most three times per session, so a session that cannot load the skill still ends.
# Off when Victor wrote "no vstack" or "不用 vstack" in the session, or VSTACK_GATE=off.
# A copy outside the plugin (in ~/.claude/hooks) steps aside when the plugin ships this file, so it never runs twice.
set -u

self_dir="$(cd "$(dirname "$0")" && pwd -P)"
plugin_copy="$HOME/.claude/vstack/hooks/vstack-mode-gate.sh"
if [ -f "$plugin_copy" ] && [ "$(cd "$(dirname "$plugin_copy")" && pwd -P)" != "$self_dir" ]; then exit 0; fi
[ "${VSTACK_GATE:-}" = "off" ] && exit 0
[ -f "$self_dir/../skills/vstack-mode/SKILL.md" ] || [ -f "$HOME/.claude/vstack/skills/vstack-mode/SKILL.md" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0

input="$(cat)"
event="$(printf '%s' "$input" | jq -r '.hook_event_name // empty')"
transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty')"
session="$(printf '%s' "$input" | jq -r '.session_id // "unknown"')"

loaded() {
  [ -f "$transcript" ] || return 1
  grep -Eq '"skill":"[^"]*vstack-mode"|command-name>/?(vstack:)?vstack-mode<|"file_path":"[^"]*vstack-mode/SKILL\.md"|This file is the whole rulebook' "$transcript"
}
opted_out() {
  [ -f "$transcript" ] || return 1
  jq -r 'select(.type == "user") | .message.content | if type == "string" then . else (map(select(.type == "text") | .text) | join(" ")) end' "$transcript" 2>/dev/null |
    grep -Eiq '(no|without|skip|don.t use) vstack|(不用|不要|别用|跳过) ?vstack'
}

case "$event" in
  SessionStart)
    echo "vstack-mode is required in every session. Before you plan, edit, or reply with a plan, load the vstack-mode skill with the Skill tool (vstack:vstack-mode, or vstack-mode on a link install). A Stop hook blocks the turn until it is loaded. Skip it only when Victor says not to use vstack."
    ;;
  Stop)
    loaded && exit 0
    opted_out && exit 0
    tries="${TMPDIR:-/tmp}/vstack-gate-$session"
    n="$(cat "$tries" 2>/dev/null || echo 0)"
    [ "$n" -ge 3 ] && exit 0
    echo $((n + 1)) > "$tries"
    echo "vstack-mode-gate: this session has not loaded vstack-mode. Load it now with the Skill tool (vstack:vstack-mode), check your work against it, then finish." >&2
    exit 2
    ;;
esac
exit 0
