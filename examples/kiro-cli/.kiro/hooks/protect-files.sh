#!/bin/bash
# Block accidental edits to protected files
# Adapted from Claude Code hook for Kiro CLI
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.tool_name')
FILE=""

# Kiro uses canonical tool names: fs_write, fs_read
if [ "$TOOL" = "fs_write" ] || [ "$TOOL" = "write" ]; then
  FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
fi

if [ -z "$FILE" ]; then
  exit 0
fi

PROTECTED_PATTERNS=(
  "Bibliography_base.bib"
  "settings.json"
)

BASENAME=$(basename "$FILE")
for PATTERN in "${PROTECTED_PATTERNS[@]}"; do
  if [[ "$BASENAME" == "$PATTERN" ]]; then
    echo "Protected file: $BASENAME" >&2
    exit 2
  fi
done

exit 0
