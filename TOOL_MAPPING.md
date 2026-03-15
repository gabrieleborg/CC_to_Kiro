# Tool Mapping Guide: Claude Code → Kiro CLI

When `cc2kiro.sh` scaffolds agent JSON files, it sets generic tool placeholders (`["read", "write", "shell"]`). This guide explains how to replace them with the correct Kiro tool names.

## Step 1: Identify Claude Code Tools Per Agent

Extract the `tools:` line from each Claude Code agent's YAML frontmatter:

```bash
for f in .claude/agents/*.md; do
    name=$(basename "$f" .md)
    tools=$(sed -n '/^---$/,/^---$/p' "$f" | grep "^tools:" | sed 's/^tools: *//')
    echo "$name: $tools"
done
```

## Step 2: Apply the Tool Name Mapping

| Claude Code Tool | Kiro CLI Tool | Notes |
|-----------------|---------------|-------|
| `Read` | `fs_read` | Read files and directories |
| `Write` | `fs_write` | Create new files |
| `Edit` | `fs_write` | Kiro uses `fs_write` with `str_replace` command for edits |
| `Bash` | `execute_bash` | Execute shell commands |
| `Grep` | `grep` | Regex text search in files |
| `Glob` | `glob` | Find files by pattern |
| `Task` | `todo_list` | Task tracking and checklists |
| `WebSearch` | `web_search` | Search the web |
| `WebFetch` | `web_fetch` | Fetch content from URLs |

### Additional Kiro Tools (no Claude Code equivalent)

These tools are available in Kiro but have no direct Claude Code counterpart. Add them to agents where useful:

| Kiro Tool | Purpose | Good candidates |
|-----------|---------|-----------------|
| `code` | AST-based code intelligence (symbol search, pattern matching) | Agents that work with code (coder, data-engineer, verifier) |
| `use_aws` | AWS CLI operations | Agents that interact with AWS resources |
| `thinking` | Explicit reasoning steps for complex decisions | Orchestrator, strategist, critics/referees |
| `knowledge` | Semantic search across indexed knowledge bases | Librarian, explorer, domain-referee |
| `use_subagent` | Delegate tasks to parallel subagents | Orchestrator |
| `read_image` | View and analyze images | Agents working with figures/charts |
| `read_document` | Extract content from PDF/Word/Excel/PowerPoint | Librarian, explorer |
| `WorkspaceSearch` | Fast text search across workspace | Any agent that searches project files |
| `introspect` | Search Kiro CLI documentation | Help/utility agents |
| `session` | Adjust session settings | Infrastructure agents |

## Step 3: Check Available MCP Tools

MCP servers extend the tool set. Check what's configured:

```bash
# Global MCP servers
cat ~/.kiro/settings/mcp.json

# Workspace MCP servers
cat .kiro/settings/mcp.json

# Legacy MCP (if useLegacyMcpJson: true)
cat ~/.aws/amazonq/mcp.json
```

MCP tools are referenced in agent configs as `@server_name/tool_name` or `@server_name` (all tools from that server). For example:

```json
{
  "tools": ["fs_read", "fs_write", "@builder-mcp"],
  "allowedTools": ["fs_read", "@builder-mcp/ReadInternalWebsites"]
}
```

Common Amazon MCP servers and their relevant tools:

| MCP Server | Key Tools | Useful For |
|------------|-----------|------------|
| `builder-mcp` | `ReadInternalWebsites`, `InternalCodeSearch`, `InternalSearch` | Agents that reference internal docs/code |
| `awslabs.document-loader-mcp-server` | Document loading tools | Agents that process documents |
| `gandalf` | Office document tools | Agents working with Word/Excel/PowerPoint |

## Step 4: Set `allowedTools` (Auto-Approved)

`allowedTools` controls which tools run without asking for permission. Set conservatively:

- **Read-only agents** (critics, referees): auto-approve all their tools
- **Write agents** (coder, writer): auto-approve reads, require approval for writes
- **Infrastructure agents** (orchestrator): auto-approve reads, require approval for bash/writes

Supports wildcards:
```json
{
  "allowedTools": ["fs_read", "grep", "glob", "fs_*"]
}
```

Special values:
- `"@builtin"` — all built-in tools
- `"@server_name"` — all tools from an MCP server

## Step 5: Handle the `model` Field

Claude Code agents use `model: inherit` to use the parent session's model. In Kiro:

- **Remove the `model` field entirely** to use the session default (recommended)
- Or set explicitly: `"model": "claude-sonnet-4"` to pin a specific model

## Example: Full Mapping

**Claude Code agent** (`.claude/agents/coder.md`):
```yaml
---
tools: Read, Write, Edit, Bash, Grep, Glob
model: inherit
---
```

**Kiro agent** (`.kiro/agents/coder.json`):
```json
{
  "name": "coder",
  "tools": ["fs_read", "fs_write", "execute_bash", "grep", "glob", "code"],
  "allowedTools": ["fs_read", "grep", "glob"],
  "prompt": "file://.kiro/agents/prompts/coder.md"
}
```

Note: `Edit` and `Write` both map to `fs_write`. The `code` tool is added because it's useful for code-focused agents.

## Quick Reference: Common Agent Patterns

**Read-only agents** (critics, referees):
```json
"tools": ["fs_read", "grep", "glob"],
"allowedTools": ["fs_read", "grep", "glob"]
```

**Code-producing agents** (coder, data-engineer):
```json
"tools": ["fs_read", "fs_write", "execute_bash", "grep", "glob", "code"],
"allowedTools": ["fs_read", "grep", "glob", "code"]
```

**Writing agents** (writer, storyteller):
```json
"tools": ["fs_read", "fs_write", "execute_bash", "grep", "glob"],
"allowedTools": ["fs_read", "grep", "glob"]
```

**Research agents** (librarian, explorer):
```json
"tools": ["fs_read", "fs_write", "grep", "glob", "web_search", "web_fetch", "knowledge"],
"allowedTools": ["fs_read", "grep", "glob", "web_search", "web_fetch"]
```

**Orchestrator/infrastructure agents**:
```json
"tools": ["fs_read", "fs_write", "execute_bash", "grep", "glob", "todo_list", "thinking", "use_subagent"],
"allowedTools": ["fs_read", "grep", "glob", "todo_list", "thinking"]
```
