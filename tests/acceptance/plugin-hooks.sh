#!/bin/bash
# The plugin's hooks run from any install path, and two plugin copies on one machine never switch each other off.
# Usage: bash tests/acceptance/plugin-hooks.sh
set -u
repo="$(cd "$(dirname "$0")/../.." && pwd -P)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" TMPDIR="$tmp"; unset VSTACK_GATE
mkdir -p "$HOME/.claude/hooks/vstack"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: want $2, got $3"; failed=1; fi; }

copy() { mkdir -p "$1"; cp -R "$repo/hooks" "$repo/skills" "$1/"; }
app="$tmp/Application Support/vstack"; cli="$tmp/synced/vstack"; checkout="$tmp/checkout"
copy "$app"; copy "$cli"; copy "$checkout"; mkdir "$checkout/.git"
cp "$repo/hooks/vstack-mode-gate.sh" "$HOME/.claude/hooks/vstack/"
echo '{"type":"user","message":{"content":"hi"}}' > "$tmp/transcript"

# Runs every command hooks.json registers for an event, the way Claude Code does. Prints the highest exit code.
n=0
event() {
  n=$((n + 1)); local worst=0 code cmd
  while IFS= read -r cmd; do
    printf '{"hook_event_name":"%s","transcript_path":"%s","session_id":"s%s"}' "$2" "$tmp/transcript" "$n" |
      CLAUDE_PLUGIN_ROOT="$1" sh -c "$cmd" >> "$tmp/out" 2>/dev/null; code=$?
    [ "$code" -gt "$worst" ] && worst=$code
  done < <(jq -r ".hooks.$2[].hooks[].command" "$1/hooks/hooks.json")
  echo "$worst"
}

check "session start works from a path with a space" 0 "$(event "$app" SessionStart)"
check "session start links ~/.claude/vstack to the plugin" "$app" "$(readlink "$HOME/.claude/vstack")"

ln -sfn "$cli" "$HOME/.claude/vstack"; : > "$tmp/out"
check "app copy still gates while the link points at the other copy" 2 "$(event "$app" Stop)"
event "$app" SessionStart > /dev/null
check "app copy still says to load vstack-mode when it takes over the link" 1 "$(grep -c 'vstack-mode is required' "$tmp/out")"
check "cli copy still gates after the app copy took the link" 2 "$(event "$cli" Stop)"

ln -sfn "$checkout" "$HOME/.claude/vstack"
check "a plugin copy steps aside for a checkout install" 0 "$(event "$app" Stop)"
ln -sfn "$app" "$HOME/.claude/vstack"
printf '{"hook_event_name":"Stop","transcript_path":"%s","session_id":"g"}' "$tmp/transcript" | "$HOME/.claude/hooks/vstack/vstack-mode-gate.sh" 2>/dev/null
check "a loose copy in ~/.claude/hooks steps aside for the plugin" 0 $?
exit $failed
