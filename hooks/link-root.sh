#!/bin/sh
# Plugin SessionStart hook. Points ~/.claude/vstack at this plugin's files, the stable path every vstack rule uses.
# A link to a git checkout, made by install.sh, wins: that machine runs vstack from the checkout. Prints nothing, so it adds nothing to the session.
root="$(cd "$(dirname "$0")/.." && pwd)"
# A Codex plugin copy never owns the link: its cache has a .git folder, so once linked no Claude copy could take it back.
case "$root" in */.codex/*) exit 0 ;; esac
[ -n "${CODEX_HOME:-}" ] && case "$root" in "$CODEX_HOME"/*) exit 0 ;; esac
link="$HOME/.claude/vstack"
if [ -L "$link" ]; then
  [ "$(readlink "$link")" = "$root" ] && exit 0
  [ -e "$link/.git" ] && exit 0
elif [ -e "$link" ]; then
  exit 0
fi
mkdir -p "$HOME/.claude"
ln -sfn "$root" "$link"
