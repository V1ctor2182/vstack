#!/bin/bash
# Claude Code SessionStart and Stop hook. Makes every session load vstack-mode.
# SessionStart: tells the agent to load the vstack-mode skill before it does anything else.
# Stop: blocks the end of a turn (exit 2) while the transcript shows no load of vstack-mode.
# It blocks at most three times per session, so a session that cannot load the skill still ends.
# Off when Victor wrote "no vstack" or "不用 vstack" in the session, or VSTACK_GATE=off.
# Fails open: no transcript, no counter file, or bad input lets the turn end.
# A loose copy (in ~/.claude/hooks) steps aside for the plugin or a checkout, and a plugin copy steps aside for a checkout, so it never runs twice.
# Two plugin copies never step aside for each other: the desktop app and the CLI each keep one, and either can own the link.
# --codex: run from Codex (codex/hooks.json). Claude copies never run there, so it never steps aside. Codex has no
# Skill tool, so a tool call that runs a reader on vstack-mode/SKILL.md, or a $vstack-mode mention, counts as loading it, and only typed user text counts as an opt-out.
set -u
codex=""; [ "${1:-}" = "--codex" ] && codex=1

self_dir="$(cd "$(dirname "$0")" && pwd -P)"
plugin_copy="$HOME/.claude/vstack/hooks/vstack-mode-gate.sh"
if [ -z "$codex" ] && [ -f "$plugin_copy" ] && [ "$(cd "$(dirname "$plugin_copy")" && pwd -P)" != "$self_dir" ]; then
  { [ -f "$self_dir/../skills/vstack-mode/SKILL.md" ] && [ ! -e "$HOME/.claude/vstack/.git" ]; } || exit 0
fi
[ "${VSTACK_GATE:-}" = "off" ] && exit 0
[ -f "$self_dir/../skills/vstack-mode/SKILL.md" ] || [ -f "$HOME/.claude/vstack/skills/vstack-mode/SKILL.md" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0

input="$(cat)"
event="$(printf '%s' "$input" | jq -r '.hook_event_name // empty')"
transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty')"
session="$(printf '%s' "$input" | jq -r '.session_id // "unknown"')"

skill_file="$self_dir/../skills/vstack-mode/SKILL.md"
[ -f "$skill_file" ] || skill_file="$HOME/.claude/vstack/skills/vstack-mode/SKILL.md"
skill_file="$(cd "$(dirname "$skill_file")" && pwd -P)/SKILL.md"

loaded() {
  [ -f "$transcript" ] || return 1
  if [ -n "$codex" ]; then
    # A read is a call that runs a reader on the file, or a $vstack-mode mention, which Codex injects as a <skill> user message.
    jq -e -n 'any(inputs; .type == "response_item" and (
      (((.payload.type // "") | test("call$")) and
        ((.payload.input // .payload.arguments // .payload.action // "") | tostring |
          test("(^|[^A-Za-z-])(cat|sed|head|tail|less|more|bat|nl|awk|Get-Content)[^;&|]*vstack-mode/SKILL\\.md"))) or
      (.payload.role == "user" and any(.payload.content[]?; (.text // "") | startswith("<skill>") and test("vstack-mode/SKILL\\.md")))))' "$transcript" >/dev/null 2>&1
    return
  fi
  grep -Eq '"skill":"[^"]*vstack-mode"|command-name>/?(vstack:)?vstack-mode<|"file_path":"[^"]*vstack-mode/SKILL\.md"' "$transcript"
}
user_opt_out() {
  grep -Eiq '(no|without|skip|(do not|don.t|not) use|not using) vstack|(不用|不要|别用|跳过|不需要) ?vstack|vstack ?(不需要|不用)'
}
opted_out() {
  [ -f "$transcript" ] || return 1
  if [ -n "$codex" ]; then
    # Codex puts AGENTS.md and the environment in user messages too; those start with "# AGENTS.md" or a tag.
    jq -r 'select(.type == "response_item" and .payload.role == "user") | .payload.content[]? | select(.type == "input_text") | .text |
      select(startswith("# AGENTS.md") or startswith("<") | not)' "$transcript" 2>/dev/null | user_opt_out
    return
  fi
  jq -r 'select(.type == "user") | .message.content | if type == "string" then . else (map(select(.type == "text") | .text) | join(" ")) end' "$transcript" 2>/dev/null |
    user_opt_out
}

case "$event" in
  SessionStart)
    if [ -n "$codex" ]; then
      echo "vstack-mode is required in every session. Before you plan, edit, or reply with a plan, read $skill_file in full with a shell command. A Stop hook blocks the turn until you have. Skip it only when Victor says not to use vstack."
    else
      echo "vstack-mode is required in every session. Before you plan, edit, or reply with a plan, load the vstack-mode skill with the Skill tool (vstack:vstack-mode, or vstack-mode on a link install). A Stop hook blocks the turn until it is loaded. Skip it only when Victor says not to use vstack."
    fi
    ;;
  Stop)
    [ -f "$transcript" ] || exit 0
    loaded && exit 0
    opted_out && exit 0
    tries="${TMPDIR:-/tmp}/vstack-gate-$(printf '%s' "$session" | tr -c 'A-Za-z0-9_-' '_')"
    n="$(cat "$tries" 2>/dev/null || echo 0)"
    case "$n" in '' | *[!0-9]*) exit 0 ;; esac
    [ "$n" -ge 3 ] && exit 0
    echo $((n + 1)) > "$tries" 2>/dev/null || exit 0
    if [ -n "$codex" ]; then
      echo "vstack-mode-gate: this session has not read vstack-mode. Read $skill_file in full now with a shell command, check your work against it, then finish." >&2
    else
      echo "vstack-mode-gate: this session has not loaded vstack-mode. Load it now with the Skill tool (vstack:vstack-mode from the plugin, vstack-mode on a link install), check your work against it, then finish." >&2
    fi
    exit 2
    ;;
esac
exit 0
