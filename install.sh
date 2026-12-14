#!/usr/bin/env bash
# Installs the telos-skills into a project so Claude Code, Codex, and Antigravity find them.
# Usage: ./install.sh <project-dir>
set -euo pipefail

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
  echo "Usage: $0 <project-dir>" >&2
  exit 1
fi

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="$(cd "$1" && pwd)"

# .agents/skills: Codex and Antigravity. .claude/skills: Claude Code.
for dest in "$target/.agents/skills" "$target/.claude/skills"; do
  mkdir -p "$dest"
  for skill in "$here"/skills/*/; do
    name="$(basename "$skill")"
    rm -rf "${dest:?}/$name"
    cp -R "$skill" "$dest/$name"
  done
  echo "Installed skills into $dest"
done

echo "Next: add the contents of $here/AGENTS.snippet.md to $target/AGENTS.md."
echo "Restart the agent so that it finds the new skills."
