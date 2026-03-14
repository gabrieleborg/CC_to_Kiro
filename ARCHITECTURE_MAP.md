# Architecture Map: Claude Code vs Kiro CLI

A side-by-side comparison of every component in both systems.

------------------------------------------------------------------------

## 1. Directory Layout

```         
CLAUDE CODE                              KIRO CLI
──────────────────────                   ──────────────────────
project-root/                            project-root/
├── CLAUDE.md          ──────────────►   ├── .kiro/steering/
│                                        │   ├── product.md
│                                        │   ├── tech.md
│                                        │   ├── structure.md
│                                        │   └── *.md (custom)
│
├── .claude/                             ├── .kiro/
│   ├── settings.json  ──────────────►   │   ├── settings/
│   │   (permissions)                    │   │   └── mcp.json
│   │   (hooks)                          │   │
│   │                                    │   ├── agents/
│   ├── agents/                          │   │   └── *.json
│   │   └── *.md       ──────────────►   │   │
│   │                                    │   ├── skills/
│   ├── skills/                          │   │   └── */SKILL.md
│   │   └── */SKILL.md ──────────────►   │   │
│   │                                    │   └── steering/
│   ├── rules/                           │       └── *.md
│   │   └── *.md       ──────────────►   │
│   │                                    │
│   └── hooks/                           │   (hooks defined inside
│       └── *.sh/*.py  ──────────────►   │    agent JSON configs)
│
├── .mcp.json          ──────────────►   ├── .kiro/settings/mcp.json
│
└── MEMORY.md          ──(no equiv)──►   (no built-in memory system)
```

------------------------------------------------------------------------

## 2. System Prompt / Project Context

### Claude Code: `CLAUDE.md`

A single markdown file at the project root. Loaded automatically every session. Contains project identity, principles, folder structure, commands, and any persistent instructions.

``` markdown
# CLAUDE.MD
**Project:** My Research Project
**Branch:** main

## Core Principles
- Plan first, verify after
- Single source of truth...

## Commands
```bash
cd Paper && xelatex main.tex
```

```         

### Kiro CLI: `.kiro/steering/*.md`

Multiple markdown files in `.kiro/steering/`. Three foundational files load automatically:

| File | Purpose |
|------|---------|
| `product.md` | Product purpose, target users, business objectives |
| `tech.md` | Frameworks, libraries, tools, constraints |
| `structure.md` | File organization, naming, architecture |

Additional `.md` files in the same directory also load automatically.

**Migration:** Split your `CLAUDE.md` into these three files plus any domain-specific custom steering files. See GUIDE.md Section 1 for details.

**AGENTS.md compatibility:** Kiro also supports `AGENTS.md` files placed in `~/.kiro/steering/` or the workspace root — they load automatically. This can serve as a transitional bridge.

---

## 3. Rules

### Claude Code: `.claude/rules/*.md`

Markdown files with free-form instructions. Each file is a separate rule that loads into context.

```markdown
# Workflow: Planning and Dependencies
## Plan-First Protocol
For any non-trivial task, enter plan mode before writing code...
```

### Kiro CLI: `.kiro/steering/*.md`

Rules map directly to steering files. There is no separate `rules/` directory — steering files serve the same purpose.

**Migration:** Move each `.claude/rules/foo.md` → `.kiro/steering/foo.md`. Content can remain identical.

------------------------------------------------------------------------

## 4. Skills

### Claude Code: `.claude/skills/*/SKILL.md`

``` yaml
---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX + BibTeX
allowed-tools: ["Bash(xelatex*)", "Read", "Write", "Edit"]
argument-hint: "[file.tex]"
---
# Compile LaTeX
Step 1: Run xelatex...
```

Key frontmatter fields: - `name` (required) - `description` (required) — used for matching user requests - `allowed-tools` — tool restrictions - `argument-hint` — hint for arguments - `disable-model-invocation` — for orchestration-only skills - `model` — model override

### Kiro CLI: `.kiro/skills/*/SKILL.md`

``` yaml
---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX + BibTeX
---
# Compile LaTeX
Step 1: Run xelatex...
```

Key frontmatter fields: - `name` (required) — lowercase, hyphens, max 64 chars - `description` (required) — max 1024 chars, critical for activation matching

**Differences:** - Kiro skills have **no `allowed-tools` field** in SKILL.md — tool restrictions are set in the agent JSON that loads the skill - Kiro skills have **no `argument-hint`** — embed usage examples in the description or body - Kiro skills have **no `disable-model-invocation`** — use agent `prompt` field for orchestration - Kiro skills activate **automatically** based on description matching (no slash commands needed, though slash invocation also works) - Reference files go in a `references/` subdirectory

**Migration:** Copy SKILL.md files, strip Claude-specific frontmatter fields, ensure `name` and `description` remain. Move tool restrictions to the agent config.

------------------------------------------------------------------------

## 5. Agents

### Claude Code: `.claude/agents/*.md`

Markdown files with YAML frontmatter:

``` markdown
---
name: writer
description: Drafts paper sections with proper structure.
tools: Read, Write, Edit, Bash, Grep, Glob
model: inherit
---
You are a **paper writer**...
```

### Kiro CLI: `.kiro/agents/*.json`

JSON configuration files:

``` json
{
  "name": "writer",
  "description": "Drafts paper sections with proper structure.",
  "tools": ["read", "write", "shell"],
  "allowedTools": ["read", "write", "shell"],
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ],
  "prompt": "You are a **paper writer**...",
  "model": "claude-sonnet-4"
}
```

**Key differences:**

| Feature | Claude Code | Kiro CLI |
|---------------------|----------------------------|-----------------------|
| Format | Markdown + YAML frontmatter | JSON |
| System prompt | Markdown body | `prompt` field (string or `file://` URI) |
| Tool names | `Read`, `Write`, `Bash` | `read`, `write`, `shell` |
| Tool restrictions | `tools` field | `tools` + `allowedTools` (auto-approve subset) |
| Resources | Implicit (rules/skills auto-load) | Explicit `resources` array with `file://` and `skill://` URIs |
| Hooks | Defined in `settings.json` | Defined inside agent JSON `hooks` field |
| Model | `model: inherit` | `"model": "claude-sonnet-4"` (explicit ID) |
| MCP servers | Separate `.mcp.json` | `mcpServers` field in agent JSON |
| Keyboard shortcut | N/A | `keyboardShortcut` field |
| Welcome message | N/A | `welcomeMessage` field |

**Migration:** Convert each `.claude/agents/*.md` to `.kiro/agents/*.json`. See GUIDE.md Section 4 for the conversion template.

------------------------------------------------------------------------

## 6. Hooks

### Claude Code: `.claude/settings.json`

Hooks are defined in the project's `settings.json` under the `hooks` key:

``` json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "path/to/hook.sh",
            "timeout": 5
          }
        ]
      }
    ],
    "PreCompact": [...],
    "PostToolUse": [...],
    "Stop": [...],
    "SessionStart": [...]
  }
}
```

Hook event types: `PreToolUse`, `PostToolUse`, `PreCompact`, `SessionStart`, `Stop`, `Notification`

### Kiro CLI: Agent JSON `hooks` field

Hooks are defined per-agent in the agent's JSON config:

``` json
{
  "name": "my-agent",
  "hooks": {
    "preToolUse": [
      {
        "command": "path/to/hook.sh",
        "matcher": "write",
        "timeout_ms": 5000
      }
    ],
    "postToolUse": [...],
    "agentSpawn": [...],
    "userPromptSubmit": [...],
    "stop": [...]
  }
}
```

**Key differences:**

| Feature | Claude Code | Kiro CLI |
|---------------------|----------------------------|-----------------------|
| Location | Global `settings.json` | Per-agent JSON config |
| Event names | `PreToolUse`, `PostToolUse`, `PreCompact`, `SessionStart`, `Stop`, `Notification` | `preToolUse`, `postToolUse`, `agentSpawn`, `userPromptSubmit`, `stop` |
| Timeout | `timeout` (seconds) | `timeout_ms` (milliseconds), default 30000 |
| Caching | N/A | `cache_ttl_seconds` |
| Matcher format | `"Edit\|Write"` (pipe-separated) | Tool aliases: `write`, `read`, `shell`; MCP: `@server/tool`; Wildcards: `*` |
| Exit code 2 | Blocks tool + shows stderr | Same behavior (preToolUse only) |
| Hook input | JSON on STDIN | JSON on STDIN with `hook_event_name`, `cwd`, `tool_name`, `tool_input` |
| No equivalent | `PreCompact`, `SessionStart`, `Notification` | `agentSpawn`, `userPromptSubmit` |

**Migration:** Move hooks from `settings.json` into each agent's JSON. Adjust event names, timeout units, and matcher syntax. See GUIDE.md Section 5.

------------------------------------------------------------------------

## 7. Permissions / Tool Allow-Lists

### Claude Code: `.claude/settings.json`

``` json
{
  "permissions": {
    "allow": [
      "Bash(git status *)",
      "Bash(xelatex *)",
      "Bash(Rscript *)"
    ]
  }
}
```

### Kiro CLI: Agent JSON `allowedTools` + `toolsSettings`

``` json
{
  "allowedTools": ["read", "write", "shell", "@git/*"],
  "toolsSettings": {
    "write": {
      "allowedPaths": ["Paper/", "scripts/"]
    }
  }
}
```

**Migration:** Claude Code's granular `Bash(command *)` patterns become Kiro's `allowedTools` array. Kiro doesn't support per-command shell patterns — use `shell` for general shell access, or restrict via hooks. See GUIDE.md Section 6.

------------------------------------------------------------------------

## 8. MCP Servers

### Claude Code: `.mcp.json` (project root)

``` json
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres", "postgresql://..."],
      "env": {}
    }
  }
}
```

### Kiro CLI: `.kiro/settings/mcp.json`

``` json
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres", "postgresql://..."],
      "env": {},
      "disabled": false
    }
  }
}
```

Also supports HTTP transport with OAuth:

``` json
{
  "mcpServers": {
    "remote-service": {
      "type": "http",
      "url": "https://api.example.com/mcp",
      "oauth": {
        "redirectUri": "127.0.0.1:8080",
        "oauthScopes": ["read", "write"]
      }
    }
  }
}
```

**Migration:** Move `.mcp.json` → `.kiro/settings/mcp.json`. Schema is nearly identical. Add `disabled` field if needed. HTTP transport and OAuth are Kiro-only features.

------------------------------------------------------------------------

## 9. Memory

### Claude Code: `MEMORY.md`

Persistent file-based memory system with structured types (user, feedback, project, reference).

### Kiro CLI: No built-in equivalent

Kiro has no native memory system. Alternatives: - Use steering files to persist important context - Use a `notes/` directory with markdown files - Use knowledge bases (indexed documentation) for large reference material

------------------------------------------------------------------------

## 10. Features Without Direct Equivalent

### Claude Code features not in Kiro CLI:

-   `MEMORY.md` persistent memory system
-   `PreCompact` / `SessionStart` hook events
-   `Notification` hook event
-   Per-command Bash permission patterns (`Bash(git status *)`)
-   `disable-model-invocation` in skills
-   `argument-hint` in skills
-   Plan mode (`EnterPlanMode` / `ExitPlanMode`)

### Kiro CLI features not in Claude Code:

-   Powers (bundled MCP tools + framework expertise with dynamic activation)
-   Knowledge bases (indexed documentation with configurable chunking)
-   `agentSpawn` hook event
-   `userPromptSubmit` hook event
-   Hook caching (`cache_ttl_seconds`)
-   Autocomplete and inline suggestions
-   `translate` command (natural language → shell)
-   `keyboardShortcut` for agent switching
-   `welcomeMessage` for agents
-   `toolAliases` for renaming tools
-   `toolsSettings` with `allowedPaths`
-   HTTP/OAuth MCP transport
-   `chat --resume-picker` for session selection