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

conflicts=0
for target in "${TARGETS[@]}"; do
  mkdir -p "$target"
  for skill in "$SKILLS_SRC"/*/; do
    name="$(basename "$skill")"
    dest="$target/$name"
    if [[ -L "$dest" && "$dest" -ef "$skill" ]]; then
      continue
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
      echo "Preserving existing skill at $dest" >&2
      conflicts=$((conflicts + 1))
      continue
    fi
    # Let ln append the basename exactly once, even if dest just appeared.
    ln -s "${skill%/}" "$target/"
  done
done
if (( conflicts )); then
  echo "Skipped $conflicts existing paths. Review the warnings above." >&2
  exit 1
fi

echo "Done! Installed mstack skills."
