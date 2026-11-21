#!/bin/sh
# Install the skills in ./skills into agent skill folders.
#   ./install.sh                 symlink into every agent folder found: ~/.claude/skills ~/.codex/skills ~/.agents/skills
#   ./install.sh DIR [DIR...]    symlink into the given skill folders (e.g. ./my-project/.claude/skills)
#   COPY=1 ./install.sh …        copy instead of symlink (no auto-update on git pull)
# An existing skill of the same name is left alone; remove it first to replace it.
set -e
src="$(cd "$(dirname "$0")" && pwd)/skills"
if [ $# -eq 0 ]; then
  for home in "$HOME/.claude" "$HOME/.codex" "$HOME/.agents"; do [ -d "$home" ] && set -- "$@" "$home/skills"; done
  [ $# -gt 0 ] || set -- "$HOME/.agents/skills"
fi
for dest in "$@"; do
  mkdir -p "$dest"
  for s in "$src"/*/; do
    name=$(basename "$s"); target="$dest/$name"
    if [ -e "$target" ] || [ -L "$target" ]; then echo "skip  $target (exists)"; continue; fi
    if [ -n "$COPY" ]; then cp -R "$s" "$target"; else ln -s "${s%/}" "$target"; fi
    echo "added $target"
  done
done
echo "RedNote MCP (optional, faster than the browser route): see skills/rednote/references/mcp-setup.md"
