#!/bin/bash
# cc2kiro-tools.sh — Map Claude Code tool names to Kiro CLI tools in scaffolded agent JSON files
#
# Usage: ./cc2kiro-tools.sh [project-dir]
#   project-dir: Path to the project (default: current directory)
#
# Prerequisites: Run cc2kiro.sh first to create .kiro/agents/*.json scaffolds.
# This script reads the original .claude/agents/*.md files to get tool declarations,
# then updates .kiro/agents/*.json with correct Kiro tool names.

set -euo pipefail

PROJECT_DIR="${1:-.}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

# --- Verify prerequisites ---
if [[ ! -d "$PROJECT_DIR/.kiro/agents" ]]; then
    echo "ERROR: No .kiro/agents/ found. Run cc2kiro.sh first."
    exit 1
fi
if [[ ! -d "$PROJECT_DIR/.claude/agents" ]]; then
    echo "ERROR: No .claude/agents/ found. Need originals for tool extraction."
    exit 1
fi

echo "=== Tool Mapping: Claude Code → Kiro CLI ==="
echo "Project: $PROJECT_DIR"
echo ""

# --- Step 1: Discover MCP tools ---
echo "[1/3] Discovering available MCP servers..."
MCP_SERVERS=""
for mcp_file in "$HOME/.kiro/settings/mcp.json" "$PROJECT_DIR/.kiro/settings/mcp.json"; do
    if [[ -f "$mcp_file" ]]; then
        # Extract non-disabled server names
        servers=$(python3 -c "
import json, sys
with open('$mcp_file') as f:
    cfg = json.load(f)
for name, srv in cfg.get('mcpServers', {}).items():
    if not srv.get('disabled', False):
        print(name)
" 2>/dev/null || true)
        if [[ -n "$servers" ]]; then
            MCP_SERVERS="$MCP_SERVERS $servers"
            echo "  Found in $mcp_file: $servers"
        fi
    fi
done
if [[ -z "$MCP_SERVERS" ]]; then
    echo "  No active MCP servers found"
fi
echo ""

# --- Step 2: Map tools per agent ---
echo "[2/3] Mapping tools for each agent..."
echo ""

map_tools() {
    local agent_name="$1"
    local claude_tools="$2"
    local description="$3"
    local desc_lower
    desc_lower=$(echo "$description" | tr '[:upper:]' '[:lower:]')

    # Classify agent role from name (primary) and description (secondary)
    local is_critic=false is_code=false is_research=false is_orchestrator=false is_writer=false
    # Name-based classification (most reliable)
    echo "$agent_name" | grep -qE "\-critic$|\-referee$" && is_critic=true
    echo "$agent_name" | grep -qE "^orchestrator$" && is_orchestrator=true
    # Description-based classification (for non-critics)
    if ! $is_critic; then
        echo "$desc_lower" | grep -qE "code|script|compil|debug|engineer|program" && is_code=true
    fi
    echo "$desc_lower" | grep -qE "research|literature|librar|explor|discover|data.sourc" && is_research=true
    echo "$desc_lower" | grep -qE "writ|draft|paper|manuscript|storytell|present|beamer|talk" && is_writer=true

    # Base 1:1 mapping
    local tools=()
    local has_write=false
    for tool in $(echo "$claude_tools" | tr ',' '\n' | sed 's/^ *//;s/ *$//'); do
        case "$tool" in
            Read)       tools+=("fs_read") ;;
            Write)      has_write=true; tools+=("fs_write") ;;
            Edit)       has_write=true
                        # Only add fs_write if not already present
                        [[ " ${tools[*]} " == *" fs_write "* ]] || tools+=("fs_write")
                        ;;
            Bash)       tools+=("execute_bash") ;;
            Grep)       tools+=("grep") ;;
            Glob)       tools+=("glob") ;;
            Task)       tools+=("todo_list") ;;
            WebSearch)  tools+=("web_search")
                        [[ " ${tools[*]} " == *" web_fetch "* ]] || tools+=("web_fetch")
                        ;;
            WebFetch)   [[ " ${tools[*]} " == *" web_fetch "* ]] || tools+=("web_fetch")
                        [[ " ${tools[*]} " == *" web_search "* ]] || tools+=("web_search")
                        ;;
        esac
    done

    # Role-based expansions
    if $is_code; then
        [[ " ${tools[*]} " == *" code "* ]] || tools+=("code")
    fi
    if $is_research; then
        [[ " ${tools[*]} " == *" knowledge "* ]] || tools+=("knowledge")
        [[ " ${tools[*]} " == *" read_document "* ]] || tools+=("read_document")
    fi
    if $is_orchestrator; then
        [[ " ${tools[*]} " == *" thinking "* ]] || tools+=("thinking")
        [[ " ${tools[*]} " == *" use_subagent "* ]] || tools+=("use_subagent")
        [[ " ${tools[*]} " == *" todo_list "* ]] || tools+=("todo_list")
    fi
    if $is_critic; then
        [[ " ${tools[*]} " == *" thinking "* ]] || tools+=("thinking")
    fi

    # Build allowedTools: auto-approve read-only tools
    local allowed=()
    for t in "${tools[@]}"; do
        case "$t" in
            fs_read|grep|glob|code|thinking|knowledge|read_document|read_image|WorkspaceSearch|web_search|web_fetch|todo_list|introspect)
                allowed+=("$t")
                ;;
        esac
    done

    # Output as JSON arrays
    local tools_json allowed_json
    tools_json=$(printf '%s\n' "${tools[@]}" | python3 -c "import json,sys; print(json.dumps([l.strip() for l in sys.stdin]))")
    allowed_json=$(printf '%s\n' "${allowed[@]}" | python3 -c "import json,sys; print(json.dumps([l.strip() for l in sys.stdin]))")

    echo "$tools_json|$allowed_json"
}

UPDATED=0
for json_file in "$PROJECT_DIR/.kiro/agents"/*.json; do
    agent_name=$(basename "$json_file" .json)
    claude_file="$PROJECT_DIR/.claude/agents/$agent_name.md"

    if [[ ! -f "$claude_file" ]]; then
        echo "  SKIP $agent_name — no matching .claude/agents/$agent_name.md"
        continue
    fi

    # Extract original tools from Claude Code frontmatter
    claude_tools=$(sed -n '/^---$/,/^---$/p' "$claude_file" | grep "^tools:" | sed 's/^tools: *//')
    if [[ -z "$claude_tools" ]]; then
        echo "  SKIP $agent_name — no tools: in frontmatter"
        continue
    fi

    # Get description from the existing JSON
    description=$(python3 -c "
import json
with open('$json_file') as f:
    print(json.load(f).get('description', ''))
")

    # Map tools
    result=$(map_tools "$agent_name" "$claude_tools" "$description")
    tools_json=$(echo "$result" | cut -d'|' -f1)
    allowed_json=$(echo "$result" | cut -d'|' -f2)

    # Update the JSON file: replace tools, allowedTools, remove model
    python3 -c "
import json
with open('$json_file') as f:
    agent = json.load(f)
agent['tools'] = json.loads('$tools_json')
agent['allowedTools'] = json.loads('$allowed_json')
agent.pop('model', None)
with open('$json_file', 'w') as f:
    json.dump(agent, f, indent=2)
    f.write('\n')
"

    echo "  $agent_name: $claude_tools → $tools_json"
    UPDATED=$((UPDATED + 1))
done

echo ""
echo "[3/3] Summary"
echo "  Updated $UPDATED agent(s)"
echo "  Model field removed (agents inherit session default)"
echo ""
echo "Next: review .kiro/agents/*.json and run 'kiro-cli agent validate'"
