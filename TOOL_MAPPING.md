# Tool Mapping Guide: Claude Code → Kiro CLI

When `cc2kiro.sh` scaffolds agent JSON files, it sets generic tool placeholders (`["read", "write", "shell"]`). This guide — and the companion script `cc2kiro-tools.sh` — explains how to replace them with correct Kiro tool names.

## Step 1: Discover Available Tools

Before mapping anything, inventory the full tool landscape.

### Built-in Kiro Tools

| Tool | Purpose |
|------|---------|
| `fs_read` | Read files and directories |
| `fs_write` | Create and edit files (`str_replace` for edits) |
| `execute_bash` | Execute shell commands |
| `grep` | Regex text search in files |
| `glob` | Find files by pattern |
| `code` | AST-based code intelligence (symbol search, pattern matching) |
| `use_aws` | AWS CLI operations |
| `web_search` | Search the web |
| `web_fetch` | Fetch content from URLs |
| `read_image` | View and analyze images |
| `read_document` | Extract content from PDF/Word/Excel/PowerPoint |
| `knowledge` | Semantic search across indexed knowledge bases |
| `thinking` | Explicit reasoning steps for complex decisions |
| `todo_list` | Task tracking and checklists |
| `use_subagent` | Delegate tasks to parallel subagents |
| `WorkspaceSearch` | Fast text search across workspace |
| `introspect` | Search Kiro CLI documentation |

### MCP Tools

Check what MCP servers are configured — these extend the tool set:

```bash
# Global MCP servers
cat ~/.kiro/settings/mcp.json

# Workspace MCP servers  
cat .kiro/settings/mcp.json

# Legacy MCP (if useLegacyMcpJson: true)
cat ~/.aws/amazonq/mcp.json
```

MCP tools are referenced as `@server_name/tool_name` or `@server_name` (all tools from that server):

```json
{
  "tools": ["fs_read", "fs_write", "@builder-mcp"],
  "allowedTools": ["fs_read", "@builder-mcp/ReadInternalWebsites"]
}
```

## Step 2: Apply the Tool Name Mapping

Each Claude Code tool maps to one or more Kiro tools. The "Always" column is the direct equivalent. The "Also consider" column lists tools worth adding based on the agent's role.

| Claude Code Tool | Always → | Also consider |
|-----------------|----------|---------------|
| `Read` | `fs_read` | `code` (code agents), `read_document` (research), `read_image` (visual), `knowledge` (research) |
| `Write` | `fs_write` | — |
| `Edit` | `fs_write` | — |
| `Bash` | `execute_bash` | — |
| `Grep` | `grep` | `WorkspaceSearch` |
| `Glob` | `glob` | — |
| `Task` | `todo_list` | `thinking` |
| `WebSearch` | `web_search` | `web_fetch` (usually paired) |
| `WebFetch` | `web_fetch` | `web_search` (usually paired) |

### Role-Based Additions

These tools have no Claude Code equivalent but are valuable for specific agent types:

| Agent Role | Add Tools | Why |
|-----------|-----------|-----|
| Orchestrator / infrastructure | `thinking`, `use_subagent` | Reasoning about dispatch; parallel agent delegation |
| Critics / referees | `thinking` | Structured evaluation reasoning |
| Research agents | `knowledge`, `read_document` | Semantic search; PDF/document ingestion |
| Code-focused agents | `code` | AST symbol search, pattern matching |

## Step 3: Set `allowedTools` (Auto-Approved)

`allowedTools` controls which tools run without asking for permission. Set conservatively:

- **Read-only agents** (critics, referees): auto-approve all their tools
- **Write agents** (coder, writer): auto-approve reads, require approval for writes
- **Infrastructure agents** (orchestrator): auto-approve reads, require approval for bash/writes

Supports wildcards:
```json
{ "allowedTools": ["fs_read", "grep", "glob", "fs_*"] }
```

Special values:
- `"@builtin"` — all built-in tools
- `"@server_name"` — all tools from an MCP server

## Step 4: Handle the `model` Field

Claude Code agents use `model: inherit` to use the parent session's model. In Kiro:

- **Remove the `model` field entirely** to use the session default (recommended)
- Or set explicitly: `"model": "claude-sonnet-4"` to pin a specific model

## Quick Reference: Common Agent Patterns

**Read-only agents** (critics, referees):
```json
"tools": ["fs_read", "grep", "glob", "thinking"],
"allowedTools": ["fs_read", "grep", "glob", "thinking"]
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
"tools": ["fs_read", "fs_write", "grep", "glob", "web_search", "web_fetch", "knowledge", "read_document"],
"allowedTools": ["fs_read", "grep", "glob", "web_search", "web_fetch", "knowledge"]
```

**Orchestrator / infrastructure agents**:
```json
"tools": ["fs_read", "fs_write", "execute_bash", "grep", "glob", "todo_list", "thinking", "use_subagent"],
"allowedTools": ["fs_read", "grep", "glob", "todo_list", "thinking"]
```
