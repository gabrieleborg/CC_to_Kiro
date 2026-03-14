#!/bin/bash
# cc2kiro.sh — Scaffold a Kiro CLI project structure from an existing Claude Code project
#
# Usage: ./cc2kiro.sh [project-dir]
#   project-dir: Path to the Claude Code project (default: current directory)
#
# This script:
#   1. Creates the .kiro/ directory structure
#   2. Copies and transforms skills
#   3. Scaffolds agent JSON files from agent markdown files
#   4. Migrates rules to steering files
#   5. Moves MCP config
#   6. Copies hook scripts
#   7. Generates a steering file from CLAUDE.md
#
# It does NOT delete any Claude Code files. Review the output and remove
# .claude/ manually once you've verified the migration.

set -euo pipefail

PROJECT_DIR="${1:-.}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

echo "=== Claude Code → Kiro CLI Migration ==="
echo "Project: $PROJECT_DIR"
echo ""

# --- Verify this looks like a Claude Code project ---
if [[ ! -d "$PROJECT_DIR/.claude" ]] && [[ ! -f "$PROJECT_DIR/CLAUDE.md" ]]; then
    echo "WARNING: No .claude/ directory or CLAUDE.md found in $PROJECT_DIR"
    echo "This may not be a Claude Code project. Continuing anyway..."
    echo ""
fi

# --- Create Kiro directory structure ---
echo "[1/7] Creating .kiro/ directory structure..."
mkdir -p "$PROJECT_DIR/.kiro/steering"
mkdir -p "$PROJECT_DIR/.kiro/skills"
mkdir -p "$PROJECT_DIR/.kiro/agents"
mkdir -p "$PROJECT_DIR/.kiro/agents/prompts"
mkdir -p "$PROJECT_DIR/.kiro/settings"
mkdir -p "$PROJECT_DIR/.kiro/hooks"
echo "  Created .kiro/{steering,skills,agents,agents/prompts,settings,hooks}/"

# --- Migrate CLAUDE.md → steering files ---
echo ""
echo "[2/7] Migrating CLAUDE.md → steering files..."
if [[ -f "$PROJECT_DIR/CLAUDE.md" ]]; then
    # Create a combined steering file as starting point
    cp "$PROJECT_DIR/CLAUDE.md" "$PROJECT_DIR/.kiro/steering/product.md"
    echo "  Copied CLAUDE.md → .kiro/steering/product.md"
    echo "  TODO: Split into product.md, tech.md, structure.md (see GUIDE.md Section 1)"

    # Also create AGENTS.md as transitional bridge
    if [[ ! -f "$PROJECT_DIR/AGENTS.md" ]]; then
        cp "$PROJECT_DIR/CLAUDE.md" "$PROJECT_DIR/AGENTS.md"
        echo "  Created AGENTS.md as transitional bridge"
    fi
else
    echo "  No CLAUDE.md found — skipping"
fi

# --- Migrate rules → steering files ---
echo ""
echo "[3/7] Migrating rules → steering files..."
if [[ -d "$PROJECT_DIR/.claude/rules" ]]; then
    RULE_COUNT=0
    find "$PROJECT_DIR/.claude/rules" -name "*.md" -not -path "*/archive/*" | while read -r rule_file; do
        basename=$(basename "$rule_file")
        cp "$rule_file" "$PROJECT_DIR/.kiro/steering/$basename"
        echo "  Copied rules/$basename → steering/$basename"
        RULE_COUNT=$((RULE_COUNT + 1))
    done
    echo "  Migrated rule files to .kiro/steering/"
else
    echo "  No .claude/rules/ found — skipping"
fi

# --- Migrate skills ---
echo ""
echo "[4/7] Migrating skills..."
if [[ -d "$PROJECT_DIR/.claude/skills" ]]; then
    find "$PROJECT_DIR/.claude/skills" -name "SKILL.md" -not -path "*/archive/*" | while read -r skill_file; do
        # Get the skill directory name
        skill_dir=$(dirname "$skill_file")
        skill_name=$(basename "$skill_dir")
        target_dir="$PROJECT_DIR/.kiro/skills/$skill_name"

        # Copy entire skill directory
        mkdir -p "$target_dir"
        cp -r "$skill_dir"/* "$target_dir/" 2>/dev/null || true

        # Strip Claude-specific frontmatter fields from SKILL.md
        if [[ -f "$target_dir/SKILL.md" ]]; then
            # Remove allowed-tools, argument-hint, disable-model-invocation, model lines
            sed -i.bak \
                -e '/^allowed-tools:/d' \
                -e '/^argument-hint:/d' \
                -e '/^disable-model-invocation:/d' \
                -e '/^model:/d' \
                "$target_dir/SKILL.md"
            rm -f "$target_dir/SKILL.md.bak"
        fi

        echo "  Migrated skill: $skill_name"
    done
else
    echo "  No .claude/skills/ found — skipping"
fi

# --- Migrate agents ---
echo ""
echo "[5/7] Migrating agents → JSON configs..."
if [[ -d "$PROJECT_DIR/.claude/agents" ]]; then
    find "$PROJECT_DIR/.claude/agents" -name "*.md" -not -path "*/archive/*" | while read -r agent_file; do
        agent_name=$(basename "$agent_file" .md)
        json_file="$PROJECT_DIR/.kiro/agents/$agent_name.json"
        prompt_file="$PROJECT_DIR/.kiro/agents/prompts/$agent_name.md"

        # Extract YAML frontmatter fields
        description=$(sed -n '/^---$/,/^---$/p' "$agent_file" | grep "^description:" | sed 's/^description: *//')
        tools_raw=$(sed -n '/^---$/,/^---$/p' "$agent_file" | grep "^tools:" | sed 's/^tools: *//')

        # Extract body (everything after second ---)
        awk 'BEGIN{c=0} /^---$/{c++; next} c>=2{print}' "$agent_file" > "$prompt_file"

        # Map tool names
        tools_json='["read", "write", "shell"]'

        # Escape description for JSON
        description_escaped=$(echo "$description" | sed 's/"/\\"/g')

        # Generate agent JSON
        cat > "$json_file" << AGENT_EOF
{
  "name": "$agent_name",
  "description": "$description_escaped",
  "tools": $tools_json,
  "allowedTools": ["read", "write"],
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ],
  "prompt": "file://.kiro/agents/prompts/$agent_name.md",
  "model": "claude-sonnet-4"
}
AGENT_EOF

        echo "  Converted agent: $agent_name (.md → .json + prompts/$agent_name.md)"
    done
else
    echo "  No .claude/agents/ found — skipping"
fi

# --- Migrate hooks ---
echo ""
echo "[6/7] Migrating hook scripts..."
if [[ -d "$PROJECT_DIR/.claude/hooks" ]]; then
    find "$PROJECT_DIR/.claude/hooks" -type f \( -name "*.sh" -o -name "*.py" \) -not -path "*/ARCHIVE/*" | while read -r hook_file; do
        basename=$(basename "$hook_file")
        cp "$hook_file" "$PROJECT_DIR/.kiro/hooks/$basename"
        chmod +x "$PROJECT_DIR/.kiro/hooks/$basename"
        echo "  Copied hook: $basename"
    done
    echo ""
    echo "  NOTE: Hook scripts are copied but NOT yet wired into agent configs."
    echo "  You must add them to each agent's 'hooks' field in the JSON config."
    echo "  See GUIDE.md Section 5 for the mapping."
else
    echo "  No .claude/hooks/ found — skipping"
fi

# --- Migrate MCP config ---
echo ""
echo "[7/7] Migrating MCP configuration..."
if [[ -f "$PROJECT_DIR/.mcp.json" ]]; then
    cp "$PROJECT_DIR/.mcp.json" "$PROJECT_DIR/.kiro/settings/mcp.json"
    echo "  Copied .mcp.json → .kiro/settings/mcp.json"
elif [[ -f "$PROJECT_DIR/.claude/mcp.json" ]]; then
    cp "$PROJECT_DIR/.claude/mcp.json" "$PROJECT_DIR/.kiro/settings/mcp.json"
    echo "  Copied .claude/mcp.json → .kiro/settings/mcp.json"
else
    echo "  No MCP config found — skipping"
fi

# --- Summary ---
echo ""
echo "=== Migration Summary ==="
echo ""
echo "Created structure:"
find "$PROJECT_DIR/.kiro" -type f | sort | while read -r f; do
    echo "  ${f#$PROJECT_DIR/}"
done
echo ""
echo "Next steps:"
echo "  1. Split .kiro/steering/product.md into product.md, tech.md, structure.md"
echo "  2. Review and fix agent JSON files (tool names, resources, model)"
echo "  3. Wire hook scripts into agent JSON 'hooks' fields"
echo "  4. Review skill SKILL.md files for Claude-specific references"
echo "  5. Run: kiro-cli agent validate"
echo "  6. Test: kiro-cli --agent <agent-name>"
echo "  7. Use CHECKLIST.md to track progress"
echo ""
echo "Original .claude/ directory is UNTOUCHED. Remove it after verifying the migration."
