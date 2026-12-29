#!/bin/bash
# In Codex: Victor's unlock phrase unlocks acceptance tests, apply_patch cannot overwrite a locked test with Add File,
# a $vstack-mode skill mention counts as loading vstack-mode, and a command that only names the file does not.
# Usage: bash tests/acceptance/codex-unlock-and-loads.sh
set -u
repo="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" TMPDIR="$tmp"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: want $2, got $3"; failed=1; fi; }

codex="$HOME/.codex/plugins/cache/vstack/vstack/local"
mkdir -p "$codex"; cp -R "$repo/." "$codex/"
skill="$codex/skills/vstack-mode/SKILL.md"

work="$tmp/work"; mkdir -p "$work/tests/acceptance"
echo one > "$work/tests/acceptance/x.sh"
git -C "$work" init -q; git -C "$work" add -A
git -C "$work" -c user.name=t -c user.email=t@example.com commit -q -m x

user_text() { jq -cn --arg t "$1" '{type:"response_item",payload:{type:"message",role:"user",content:[{type:"input_text",text:$t}]}}'; }
transcript() { # file, then lines
  local f="$1"; shift
  printf '%s\n' '{"type":"session_meta","payload":{"id":"s1"}}' "$@" > "$f"
}
guard() { # transcript patch
  jq -cn --arg t "$1" --arg p "$2" --arg c "$work" \
    '{hook_event_name:"PreToolUse",tool_name:"apply_patch",cwd:$c,transcript_path:$t,tool_use_id:"u1",tool_input:{command:("*** Begin Patch\n" + $p + "\n*** End Patch")}}' |
    "$codex/hooks/acceptance-guard.sh" --codex 2>/dev/null
  echo $?
}
gate() {
  jq -cn --arg t "$1" --arg c "$work" '{hook_event_name:"Stop",session_id:"s1",cwd:$c,transcript_path:$t}' |
    "$codex/hooks/vstack-mode-gate.sh" --codex 2>/dev/null
  echo $?
}

plain="$tmp/plain.jsonl"; transcript "$plain" "$(user_text 'fix the login bug')"
check "Add File over a locked test is blocked" 2 "$(guard "$plain" $'*** Add File: tests/acceptance/x.sh\n+overwritten')"

unlocked="$tmp/unlocked.jsonl"; transcript "$unlocked" "$(user_text '解锁验收测试，这个测试写错了')"
check "after Victor unlocks in Codex, a locked test can be patched" 0 "$(guard "$unlocked" $'*** Update File: tests/acceptance/x.sh\n@@\n one\n+two')"

mention="$tmp/mention.jsonl"
transcript "$mention" "$(user_text '$vstack-mode fix the login bug')" "$(user_text "<skill>
<name>vstack-mode</name>
<path>$skill</path>
# vstack mode
</skill>")"
check "a \$vstack-mode skill mention counts as loading vstack-mode" 0 "$(gate "$mention")"

named="$tmp/named.jsonl"
transcript "$named" "$(user_text 'fix the login bug')" \
  "$(jq -cn --arg p "$skill" '{type:"response_item",payload:{type:"function_call",name:"exec_command",arguments:({cmd:("ls -l " + $p)}|tostring)}}')"
check "a command that only lists vstack-mode/SKILL.md does not count as reading it" 2 "$(gate "$named")"
exit $failed
