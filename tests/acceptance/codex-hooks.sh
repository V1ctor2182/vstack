#!/bin/bash
# In Codex, vstack's hooks work the way they do in Claude Code: the mode gate passes once the agent has read
# vstack-mode, Victor can turn it off, committed acceptance tests are locked against apply_patch, and the Codex
# install never takes the ~/.claude/vstack link from the Claude copies.
# Runs every hook the way Codex does: the commands in the plugin's Codex hook list whose matcher fits the tool.
# Usage: bash tests/acceptance/codex-hooks.sh
set -u
repo="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" TMPDIR="$tmp"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: want $2, got $3"; failed=1; fi; }

manifest="$repo/.codex-plugin/plugin.json"
[ -f "$manifest" ] || { echo "FAIL the plugin has a Codex manifest at .codex-plugin/plugin.json"; exit 1; }
hooks_rel="$(jq -r '.hooks // empty' "$manifest")"
[ -n "$hooks_rel" ] || { echo "FAIL the Codex manifest names a hook list"; exit 1; }

# A Codex plugin cache copy, and a Claude copy that is a git checkout and owns the link.
codex="$HOME/.codex/plugins/cache/vstack/vstack/local"
claude="$tmp/checkout/vstack"
for c in "$codex" "$claude"; do mkdir -p "$c"; cp -R "$repo/." "$c/"; done
mkdir -p "$claude/.git" "$HOME/.claude"
ln -s "$claude" "$HOME/.claude/vstack"
hook_list="$codex/${hooks_rel#./}"

# codex_run <event> <tool or ""> <json input>: runs each matching command, prints the highest exit code.
codex_run() {
  local worst=0 code cmd
  : > "$tmp/out"; : > "$tmp/err"
  while IFS= read -r cmd; do
    [ -n "$cmd" ] || continue
    printf '%s' "$3" | CLAUDE_PLUGIN_ROOT="$codex" sh -c "$cmd" >> "$tmp/out" 2>> "$tmp/err"
    code=$?
    [ "$code" -gt "$worst" ] && worst=$code
  done <<EOF
$(jq -r --arg e "$1" --arg t "$2" '.hooks[$e][]? | select(($t == "") or ((.matcher // "") == "") or ($t | test(.matcher))) | .hooks[].command' "$hook_list")
EOF
  echo "$worst"
}

work="$tmp/work"; mkdir -p "$work/tests/acceptance"
echo one > "$work/tests/acceptance/x.sh"; echo src > "$work/src.txt"
git -C "$work" init -q; git -C "$work" add -A
git -C "$work" -c user.name=t -c user.email=t@example.com commit -q -m x

skill="$codex/skills/vstack-mode/SKILL.md"
line() { printf '%s\n' "$1" >> "$2"; }
user_text() { jq -cn --arg t "$1" '{type:"response_item",payload:{type:"message",role:"user",content:[{type:"input_text",text:$t}]}}'; }
start_transcript() {
  : > "$1"
  line '{"type":"session_meta","payload":{"id":"s1","originator":"codex_exec"}}' "$1"
  line "$(jq -cn --arg p "$skill" '{type:"response_item",payload:{type:"message",role:"developer",content:[{type:"input_text",text:("<skills_instructions>\n- vstack:vstack-mode (file: " + $p + ")")}]}}')" "$1"
  line "$(user_text '# AGENTS.md instructions

<INSTRUCTIONS>
Skip vstack-mode only when Victor says "no vstack" or "不用 vstack".
</INSTRUCTIONS>')" "$1"
  line "$(user_text 'fix the login bug')" "$1"
}
stop() { jq -cn --arg t "$1" --arg c "$work" '{hook_event_name:"Stop",session_id:"s1",cwd:$c,transcript_path:$t}'; }

t1="$tmp/t1.jsonl"; start_transcript "$t1"
check "the gate blocks a Codex turn that never read vstack-mode" 2 "$(codex_run Stop "" "$(stop "$t1")")"
check "the gate's message tells Codex which file to read" yes "$(grep -q 'vstack-mode/SKILL.md' "$tmp/err" && echo yes || echo no)"

t2="$tmp/t2.jsonl"; start_transcript "$t2"
line "$(jq -cn --arg p "$skill" '{type:"response_item",payload:{type:"custom_tool_call",name:"exec",input:("text((await tools.exec_command({cmd:\"cat " + $p + "\"})).output)")}}')" "$t2"
check "the gate passes once Codex has read vstack-mode" 0 "$(codex_run Stop "" "$(stop "$t2")")"

t3="$tmp/t3.jsonl"; start_transcript "$t3"
line "$(user_text '不用 vstack，直接改')" "$t3"
check "the gate stays off when Victor says not to use vstack" 0 "$(codex_run Stop "" "$(stop "$t3")")"

codex_run SessionStart "" "$(jq -cn --arg c "$work" '{hook_event_name:"SessionStart",session_id:"s1",cwd:$c,source:"startup"}')" > /dev/null
check "the session-start message names the file Codex reads" yes "$(grep -q 'vstack-mode/SKILL.md' "$tmp/out" && echo yes || echo no)"
check "a Codex session start leaves the ~/.claude/vstack link alone" "$claude" "$(readlink "$HOME/.claude/vstack")"
CLAUDE_PLUGIN_ROOT="$codex" "$codex/hooks/link-root.sh" < /dev/null
check "link-root run from the Codex cache leaves the link alone" "$claude" "$(readlink "$HOME/.claude/vstack")"

patch() { jq -cn --arg p "$1" --arg c "$work" '{hook_event_name:"PreToolUse",tool_name:"apply_patch",cwd:$c,tool_use_id:"u1",tool_input:{command:("*** Begin Patch\n" + $p + "\n*** End Patch")}}'; }
check "apply_patch that updates a locked test is blocked" 2 "$(codex_run PreToolUse apply_patch "$(patch $'*** Update File: tests/acceptance/x.sh\n@@\n one\n+two')")"
check "apply_patch that names a locked test by its full path is blocked" 2 "$(codex_run PreToolUse apply_patch "$(patch "*** Update File: $work/tests/acceptance/x.sh"$'\n@@\n one\n+two')")"
check "apply_patch that deletes a locked test is blocked" 2 "$(codex_run PreToolUse apply_patch "$(patch '*** Delete File: tests/acceptance/x.sh')")"
check "apply_patch that moves a file onto a locked test is blocked" 2 "$(codex_run PreToolUse apply_patch "$(patch $'*** Update File: src.txt\n*** Move to: tests/acceptance/x.sh\n@@\n src')")"
check "apply_patch that adds a new acceptance test is allowed" 0 "$(codex_run PreToolUse apply_patch "$(patch $'*** Add File: tests/acceptance/new.sh\n+echo new')")"
check "apply_patch on other files is allowed" 0 "$(codex_run PreToolUse apply_patch "$(patch $'*** Update File: src.txt\n@@\n-src\n+src2')")"
exit $failed
