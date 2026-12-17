#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"

TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.gemini/antigravity/skills"
)

if [ -d "$HOME/.t3/userdata/providers/antigravity" ]; then
  for dir in "$HOME/.t3/userdata/providers/antigravity"/*; do
    [ -d "$dir/config" ] && TARGETS+=("$dir/config/skills")
  done
fi

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"
  for skill in "$SKILLS_SRC"/*/; do
    name="$(basename "$skill")"
    dest="$target/$name"
    rm -rf "$dest"
    ln -s "$skill" "$dest"
  done
  echo "Linked -> $target"
done

echo "Done! Installed mstack skills."
