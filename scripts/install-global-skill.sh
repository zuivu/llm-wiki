#!/usr/bin/env bash
# Install the llm-wiki skill at the user level so /llm-wiki works in every repo.
# The skill is self-contained (schema + variant templates are bundled), so a
# plain copy is all that's needed.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO_DIR/.cursor/skills/llm-wiki"
DEST="${HOME}/.cursor/skills/llm-wiki"

if [ ! -d "$SRC" ]; then
  echo "error: skill not found at $SRC" >&2
  exit 1
fi

mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"
cp -r "$SRC" "$DEST"

echo "Installed llm-wiki skill -> $DEST"
echo "Restart Cursor, then type /llm-wiki in Agent chat (any repo)."
