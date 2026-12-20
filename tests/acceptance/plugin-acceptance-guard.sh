#!/bin/bash
# With two plugin copies on one machine, each copy's acceptance guard keeps working, and neither reports Victor's own edit.
# Usage: bash tests/acceptance/plugin-acceptance-guard.sh
set -u
repo="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" TMPDIR="$tmp"
mkdir -p "$HOME/.claude"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: want $2, got $3"; failed=1; fi; }

a="$tmp/Application Support/vstack"; b="$tmp/synced/vstack"
for c in "$a" "$b"; do mkdir -p "$c"; cp -R "$repo/hooks" "$repo/skills" "$c/"; done
ln -s "$b" "$HOME/.claude/vstack"

work="$tmp/work"; locked="$work/tests/acceptance/x.sh"
mkdir -p "$work/tests/acceptance"; echo one > "$locked"
git -C "$work" init -q; git -C "$work" add -A
git -C "$work" -c user.name=t -c user.email=t@example.com commit -q -m x

guard() { # copy event tool
  jq -n --arg e "$2" --arg t "$3" --arg c "$work" --arg p "$locked" \
    '{hook_event_name:$e,tool_name:$t,cwd:$c,tool_use_id:"u1",tool_input:{file_path:$p,command:"ls"}}' |
    "$1/hooks/acceptance-guard.sh" 2>/dev/null
  echo $?
}

check "the copy without the link blocks an edit" 2 "$(guard "$a" PreToolUse Edit)"
check "the copy with the link blocks an edit" 2 "$(guard "$b" PreToolUse Edit)"

echo "by hand" > "$locked"
guard "$a" PreToolUse Bash > /dev/null; guard "$b" PreToolUse Bash > /dev/null
check "the first copy leaves an earlier hand edit alone" 0 "$(guard "$a" PostToolUse Bash)"
check "the second copy leaves an earlier hand edit alone" 0 "$(guard "$b" PostToolUse Bash)"

git -C "$work" checkout -q HEAD -- .
guard "$a" PreToolUse Bash > /dev/null; echo "by command" > "$locked"
check "a command that changes a locked test is reported" 2 "$(guard "$a" PostToolUse Bash)"
exit $failed
