#!/bin/bash
# cc2kiro-cleanup.sh — Remove Claude Code artifacts after a verified Kiro migration
#
# Usage: ./cc2kiro-cleanup.sh [--dry-run] [project-dir]
#   --dry-run    Preview what will be deleted without removing anything
#   project-dir  Path to the project (default: current directory)

set -euo pipefail

DRY_RUN=false
PROJECT_DIR=""

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        *) PROJECT_DIR="$arg" ;;
    esac
done

PROJECT_DIR="${PROJECT_DIR:-.}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

# --- Verify .kiro/ exists (migration must have run first) ---
if [[ ! -d "$PROJECT_DIR/.kiro" ]]; then
    echo "ERROR: No .kiro/ directory found in $PROJECT_DIR"
    echo "Run cc2kiro.sh first to scaffold the Kiro structure."
    exit 1
fi

echo "=== Claude Code Cleanup ==="
echo "Project: $PROJECT_DIR"
if $DRY_RUN; then
    echo "Mode: DRY RUN (nothing will be deleted)"
fi
echo ""

# --- Build list of targets ---
TARGETS=()

[[ -d "$PROJECT_DIR/.claude" ]] && TARGETS+=(".claude/")
[[ -f "$PROJECT_DIR/CLAUDE.md" ]] && TARGETS+=("CLAUDE.md")
[[ -f "$PROJECT_DIR/MEMORY.md" ]] && TARGETS+=("MEMORY.md")
[[ -f "$PROJECT_DIR/AGENTS.md" ]] && TARGETS+=("AGENTS.md")

# Only remove .mcp.json if it was migrated to .kiro/settings/mcp.json
if [[ -f "$PROJECT_DIR/.mcp.json" ]] && [[ -f "$PROJECT_DIR/.kiro/settings/mcp.json" ]]; then
    TARGETS+=(".mcp.json")
fi

if [[ ${#TARGETS[@]} -eq 0 ]]; then
    echo "Nothing to clean up — no Claude Code artifacts found."
    exit 0
fi

echo "Targets:"
for target in "${TARGETS[@]}"; do
    if [[ "$target" == */ ]]; then
        count=$(find "$PROJECT_DIR/$target" -type f | wc -l | tr -d ' ')
        echo "  $target ($count files)"
    else
        echo "  $target"
    fi
done
echo ""

if $DRY_RUN; then
    echo "Dry run complete. Re-run without --dry-run to delete these files."
    exit 0
fi

# --- Confirm ---
read -p "Delete these Claude Code artifacts? [y/N] " confirm
if [[ "$confirm" != [yY] ]]; then
    echo "Aborted."
    exit 0
fi

# --- Delete ---
for target in "${TARGETS[@]}"; do
    rm -rf "$PROJECT_DIR/$target"
    echo "  Removed $target"
done

echo ""
echo "Cleanup complete. Claude Code artifacts removed."
echo "Commit the deletions: git add -A && git commit -m 'chore: remove Claude Code artifacts after Kiro migration'"
