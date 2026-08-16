#!/usr/bin/env bash
# Installs the multi-model-panel skill and its relay agents user-wide.
# Overwrites existing ~/.claude/agents/{codex,grok,antigravity}.md — that is
# the intended upgrade path for the relays' file-capture protocol.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.claude/skills" "$HOME/.claude/agents"

rm -rf "$HOME/.claude/skills/multi-model-panel"
cp -R "$SRC/skills/multi-model-panel" "$HOME/.claude/skills/"
cp "$SRC"/skills/multi-model-panel/references/agent-templates/*.md "$HOME/.claude/agents/"

echo "Installed skill  -> ~/.claude/skills/multi-model-panel"
echo "Installed relays -> ~/.claude/agents/{codex,grok,antigravity}.md"

printf "Panel seats available on this machine:"
found=0
for c in codex grok agy; do
  if command -v "$c" >/dev/null 2>&1; then printf " %s" "$c"; found=1; fi
done
if [ "$found" -eq 0 ]; then printf " none — install codex/grok/agy to seat the panel"; fi
echo
