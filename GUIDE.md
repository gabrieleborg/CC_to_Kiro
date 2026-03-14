# Migration Guide: Claude Code → Kiro CLI

Step-by-step instructions for migrating every component of a Claude Code agentic workflow to Kiro CLI. Read ARCHITECTURE_MAP.md first for context.

---

## Prerequisites

Install Kiro CLI:

```bash
# macOS
curl -fsSL https://cli.kiro.dev/install | bash

# Verify
kiro-cli --version
kiro-cli doctor
```

---

## Section 1: CLAUDE.md → Steering Files

### What changes

Claude Code loads a single `CLAUDE.md` from the project root. Kiro CLI loads **all `.md` files** from `.kiro/steering/` automatically.

### Step 1.1: Create the steering directory

```bash
mkdir -p .kiro/steering
```

### Step 1.2: Split CLAUDE.md into foundational files

Kiro recognizes three foundational steering files. Map your CLAUDE.md sections:

**`.kiro/steering/product.md`** — Extract from CLAUDE.md:
- Project name, institution, branch
- Core principles and philosophy
- Research question / product purpose
- Current project state
- Quality thresholds and gates

```markdown
# Product Context

**Project:** Applied Econometrics Research
**Institution:** University of Example

## Core Principles
- Plan first — enter plan mode before non-trivial tasks
- Verify after — compile and confirm output at the end of every task
- Single source of truth — Paper main.tex is authoritative

## Quality Thresholds
| Score | Gate   | Applies To          |
|-------|--------|---------------------|
| 80    | Commit | Weighted aggregate  |
| 90    | PR     | Weighted aggregate  |
| 95    | Submit | All components ≥80  |
```

**`.kiro/steering/tech.md`** — Extract from CLAUDE.md:
- Build/compile commands
- Tool versions and requirements
- Language preferences (R, Python, Stata, etc.)
- LaTeX compilation pipeline
- External tool configurations

```markdown
# Technical Context

## Build Commands

### Paper compilation (3-pass, XeLaTeX only)
```bash
cd Paper && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
BIBINPUTS=..:$BIBINPUTS bibtex main
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode main.tex
```

## Language Preferences
- Primary: R (tidyverse style)
- Secondary: Python (matplotlib for figures)
- LaTeX: XeLaTeX only (never pdflatex)
```

**`.kiro/steering/structure.md`** — Extract from CLAUDE.md:
- Folder structure
- File naming conventions
- Import patterns
- Architecture decisions

```markdown
# Project Structure

```
project-root/
├── Paper/main.tex          # Source of truth
├── Paper/sections/          # Section-level .tex files
├── Talks/                   # Beamer presentations
├── Data/raw/                # Original data (gitignored)
├── Data/cleaned/            # Processed datasets
├── Figures/                 # Publication figures
├── Tables/                  # Publication tables
├── scripts/R/               # Analysis code
├── quality_reports/         # Plans, logs, reviews
└── Preambles/header.tex     # Shared LaTeX headers
```
```

### Step 1.3: Create additional steering files from remaining CLAUDE.md content

Any CLAUDE.md sections that don't fit the three foundational files become custom steering files:

```bash
# Example: Beamer environments → .kiro/steering/beamer-environments.md
# Example: Skills reference → .kiro/steering/skills-reference.md
# Example: Variable definitions → .kiro/steering/variables.md
```

### Step 1.4: Transitional bridge with AGENTS.md

If you want a quick migration without splitting files, Kiro supports `AGENTS.md` at the workspace root. You can:

1. Rename `CLAUDE.md` → `AGENTS.md` as a temporary measure
2. Gradually split content into `.kiro/steering/` files
3. Delete `AGENTS.md` once steering files are complete

---

## Section 2: Rules → Steering Files

### What changes

Claude Code rules in `.claude/rules/*.md` map 1:1 to Kiro steering files in `.kiro/steering/*.md`.

### Step 2.1: Copy rules

```bash
# For each rule file:
cp .claude/rules/workflow.md .kiro/steering/workflow.md
cp .claude/rules/quality.md .kiro/steering/quality.md
cp .claude/rules/agents.md .kiro/steering/agents-rules.md
cp .claude/rules/content-standards.md .kiro/steering/content-standards.md
# ... repeat for all rule files
```

### Step 2.2: Content adjustments

Rule content can remain **identical** in most cases. However, review for:

- **Claude Code-specific references:** Replace `CLAUDE.md` with "steering files" or "product.md"
- **Tool name references:** Replace `Edit`, `Write`, `Bash`, `Grep`, `Glob`, `Task` with Kiro equivalents (`write`, `read`, `shell`)
- **Hook references:** Update paths from `.claude/hooks/` to match your new agent config
- **Skill references:** Replace `/skill-name` slash command references with natural language descriptions (Kiro skills activate automatically by description matching)

### Step 2.3: Consolidation opportunity

If you have many small rule files, consider merging related ones. Kiro loads all steering files, so fewer files = less token overhead:

```
.claude/rules/quality.md          ──► .kiro/steering/quality.md
.claude/rules/quality-gates.md    ──┘  (merge into one file)

.claude/rules/workflow.md         ──► .kiro/steering/workflow.md
.claude/rules/plan-first-workflow.md ┘  (merge into one file)
```

---

## Section 3: Skills → Skills

### What changes

The format is nearly identical. The main differences:
1. Directory moves from `.claude/skills/` → `.kiro/skills/`
2. Claude-specific frontmatter fields are stripped
3. Tool restrictions move to the agent config

### Step 3.1: Copy skill directories

```bash
cp -r .claude/skills/* .kiro/skills/
```

### Step 3.2: Update SKILL.md frontmatter

**Before (Claude Code):**

```yaml
---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX + BibTeX
allowed-tools: ["Bash(xelatex*)", "Read", "Write", "Edit"]
argument-hint: "[file.tex]"
disable-model-invocation: true
model: inherit
---
```

**After (Kiro CLI):**

```yaml
---
name: compile-latex
description: Compile LaTeX documents with 3-pass XeLaTeX + BibTeX. Use when building PDF output from .tex files, running xelatex, or fixing LaTeX compilation errors.
---
```

Changes:
- **Remove** `allowed-tools` — set in agent JSON instead
- **Remove** `argument-hint` — embed usage examples in the description or body text
- **Remove** `disable-model-invocation` — no equivalent; use agent `prompt` for orchestration
- **Remove** `model` — set in agent JSON instead
- **Expand** `description` — Kiro uses this for automatic activation matching, so include keywords users might say

### Step 3.3: Update skill body content

Review the markdown body for:

- **Tool name references:** `Edit` → `write`/`edit`, `Bash(...)` → `shell`, etc.
- **Slash command references:** `/other-skill` references should describe the behavior instead (Kiro matches by description, not command names)
- **Agent dispatch references:** If a skill dispatches Claude Code agents by name, update to reference Kiro agent names or describe the desired behavior

### Step 3.4: Reference files

If a skill has supporting files, organize them in a `references/` subdirectory:

```
.kiro/skills/compiledeck/
├── SKILL.md
└── references/
    ├── tikz_rules.md
    ├── palette_reference.md
    └── domain_patterns.md
```

Kiro loads reference files only when the SKILL.md instructions direct it to read them.

### Step 3.5: Register skills with agents

Unlike Claude Code (where skills auto-load globally), Kiro skills require explicit registration in each agent that should use them:

```json
{
  "name": "my-agent",
  "resources": [
    "skill://.kiro/skills/*/SKILL.md"
  ]
}
```

Use glob patterns to load all skills, or be selective:

```json
{
  "resources": [
    "skill://.kiro/skills/compile-latex/SKILL.md",
    "skill://.kiro/skills/analyze/SKILL.md"
  ]
}
```

---

## Section 4: Agents → Agent JSON Configs

### What changes

Claude Code agents are markdown files with YAML frontmatter. Kiro agents are JSON files. This is the most involved conversion.

### Step 4.1: Conversion template

**Claude Code agent (`.claude/agents/writer.md`):**

```markdown
---
name: writer
description: Drafts paper sections with proper structure.
tools: Read, Write, Edit, Bash, Grep, Glob
model: inherit
---
You are a **paper writer** — the coauthor who drafts publication-quality manuscripts.
[... full system prompt ...]
```

**Kiro CLI agent (`.kiro/agents/writer.json`):**

```json
{
  "name": "writer",
  "description": "Drafts paper sections with proper structure.",
  "tools": ["read", "write", "shell"],
  "allowedTools": ["read", "write"],
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ],
  "prompt": "file://.kiro/agents/prompts/writer.md",
  "model": "claude-sonnet-4"
}
```

### Step 4.2: Tool name mapping

| Claude Code | Kiro CLI |
|-------------|----------|
| `Read` | `read` |
| `Write` | `write` |
| `Edit` | `write` (Kiro uses `write` for both create and edit) |
| `Bash` | `shell` |
| `Grep` | `read` (search is part of read capabilities) |
| `Glob` | `read` |
| `Task` | (use shell or built-in task management) |
| `Agent` | (use delegate mode or multi-agent orchestration) |
| `WebFetch` | (configure via MCP server) |
| `WebSearch` | (configure via MCP server) |

For all built-in tools: `"@builtin"` or `"*"` (all tools).

### Step 4.3: Externalize long prompts

For agents with long system prompts (common in research workflows), use the `file://` URI:

1. Create a prompts directory:
   ```bash
   mkdir -p .kiro/agents/prompts
   ```

2. Save the markdown body to a file:
   ```bash
   # Extract everything below the YAML frontmatter
   sed '1,/^---$/d' .claude/agents/writer.md > .kiro/agents/prompts/writer.md
   ```

3. Reference it in the agent JSON:
   ```json
   { "prompt": "file://.kiro/agents/prompts/writer.md" }
   ```

### Step 4.4: Resource loading

Claude Code agents implicitly load all rules and skills. Kiro agents require explicit resource declarations:

```json
{
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ]
}
```

For agents that need specific subsets:

```json
{
  "resources": [
    "file://.kiro/steering/product.md",
    "file://.kiro/steering/quality.md",
    "skill://.kiro/skills/compile-latex/SKILL.md"
  ]
}
```

### Step 4.5: Model specification

| Claude Code | Kiro CLI |
|-------------|----------|
| `model: inherit` | Omit `model` field (inherits default) |
| `model: claude-sonnet-4-20250514` | `"model": "claude-sonnet-4"` |
| `model: opus` | `"model": "claude-opus-4"` |

### Step 4.6: Orchestrator / multi-agent patterns

Claude Code's orchestrator agent pattern (dispatching worker-critic pairs) requires adaptation in Kiro:

**Option A: Single orchestrator agent with instructions**

Create one comprehensive orchestrator agent whose `prompt` contains dispatch instructions. Workers and critics become skills or prompt templates that the orchestrator invokes through its instructions.

```json
{
  "name": "orchestrator",
  "description": "Manages agent dispatch, quality gates, and phase transitions.",
  "tools": ["*"],
  "allowedTools": ["read", "write", "shell"],
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/*/SKILL.md"
  ],
  "prompt": "file://.kiro/agents/prompts/orchestrator.md"
}
```

**Option B: Multiple agents with `/agent swap`**

Create separate agent JSON files for each role and switch between them:

```bash
kiro-cli --agent orchestrator   # Start with orchestrator
> /agent swap writer            # Switch to writer agent
> /agent swap coder-critic      # Switch to critic
```

**Option C: Delegate mode**

If Kiro supports delegate mode (`chat.enableDelegate` setting), agents can spawn sub-agents:

```json
{
  "name": "orchestrator",
  "tools": ["*"],
  "allowedTools": ["read", "write", "shell"]
}
```

The orchestrator's prompt instructs it to use the delegate tool to spawn specialized agents.

### Step 4.7: Complete conversion example

**Claude Code (`.claude/agents/coder.md`):**

```markdown
---
name: coder
description: Implements analysis scripts in R/Stata/Python.
tools: Read, Write, Edit, Bash, Grep, Glob
model: inherit
---
You are a **coder** — you implement analysis scripts.
You follow the strategy memo faithfully.
You save all scripts to scripts/R/.
You create publication-ready output in Tables/ and Figures/.
```

**Kiro CLI (`.kiro/agents/coder.json`):**

```json
{
  "name": "coder",
  "description": "Implements analysis scripts in R, Stata, or Python following the strategy memo.",
  "tools": ["read", "write", "shell"],
  "allowedTools": ["read", "write", "shell"],
  "resources": [
    "file://.kiro/steering/**/*.md",
    "skill://.kiro/skills/analyze/SKILL.md"
  ],
  "prompt": "You are a **coder** — you implement analysis scripts.\nYou follow the strategy memo faithfully.\nYou save all scripts to scripts/R/.\nYou create publication-ready output in Tables/ and Figures/.",
  "model": "claude-sonnet-4"
}
```

---

## Section 5: Hooks Migration

### What changes

Claude Code hooks live in `settings.json` at the project level and apply globally. Kiro hooks live inside each agent's JSON config and apply per-agent.

### Step 5.1: Event name mapping

| Claude Code | Kiro CLI | Notes |
|-------------|----------|-------|
| `PreToolUse` | `preToolUse` | Same behavior |
| `PostToolUse` | `postToolUse` | Same behavior |
| `Stop` | `stop` | Same behavior |
| `PreCompact` | *(no equivalent)* | Use `stop` or `agentSpawn` as workaround |
| `SessionStart` | `agentSpawn` | Fires when agent initializes |
| `Notification` | *(no equivalent)* | Handle via `stop` hook |
| *(no equivalent)* | `userPromptSubmit` | Fires on user message |

### Step 5.2: Matcher syntax mapping

| Claude Code | Kiro CLI |
|-------------|----------|
| `"Edit\|Write"` | `"write"` (covers both) |
| `"Bash"` | `"shell"` |
| `"Bash\|Task"` | `"shell"` |
| `"Read"` | `"read"` |
| *(no equivalent)* | `"@git"`, `"@git/status"` (MCP tools) |
| *(no equivalent)* | `"*"` (all tools), `"@builtin"` (built-in only) |

### Step 5.3: Timeout conversion

Claude Code uses seconds; Kiro uses milliseconds:

```
Claude Code: "timeout": 5     →  Kiro: "timeout_ms": 5000
Claude Code: "timeout": 10    →  Kiro: "timeout_ms": 10000
Claude Code: "timeout": 30    →  Kiro: "timeout_ms": 30000
```

### Step 5.4: Hook script adaptation

Claude Code hooks receive JSON on STDIN. Kiro hooks also receive JSON on STDIN but with slightly different field names:

**Claude Code STDIN:**
```json
{
  "tool_name": "Edit",
  "tool_input": { "file_path": "/path/to/file" }
}
```

**Kiro CLI STDIN:**
```json
{
  "hook_event_name": "preToolUse",
  "cwd": "/path/to/project",
  "tool_name": "fs_write",
  "tool_input": { "file_path": "/path/to/file" }
}
```

Key differences:
- Kiro adds `hook_event_name` and `cwd`
- Tool names use canonical forms: `fs_write`, `fs_read`, `execute_bash` (but aliases `write`, `read`, `shell` also work in matchers)
- `postToolUse` includes `tool_response` field

### Step 5.5: Convert a protect-files hook

**Claude Code (`.claude/settings.json` + `.claude/hooks/protect-files.sh`):**

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect-files.sh",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

**Kiro CLI (inside `.kiro/agents/my-agent.json`):**

```json
{
  "hooks": {
    "preToolUse": [
      {
        "command": ".kiro/hooks/protect-files.sh",
        "matcher": "write",
        "timeout_ms": 5000
      }
    ]
  }
}
```

Note: Kiro hooks don't use the nested `hooks` array structure or `type` field. Each hook object has `command`, optional `matcher`, and optional `timeout_ms` directly.

### Step 5.6: Handling PreCompact (no direct equivalent)

Claude Code's `PreCompact` hook fires before context compaction. In Kiro:

1. **Use `stop` hook** to save state after each turn (more frequent but ensures state is always current)
2. **Use steering files** to persist critical context that should survive compaction
3. **Use `agentSpawn` hook** to restore state when a new session begins

### Step 5.7: Hook script location

Move hook scripts to a consistent location:

```bash
mkdir -p .kiro/hooks
cp .claude/hooks/*.sh .kiro/hooks/
cp .claude/hooks/*.py .kiro/hooks/
chmod +x .kiro/hooks/*
```

Update environment variable references in scripts:
- `$CLAUDE_PROJECT_DIR` → use `cwd` from STDIN JSON, or `$PWD`

---

## Section 6: Permissions → allowedTools

### What changes

Claude Code's granular `Bash(command *)` permission patterns become Kiro's `allowedTools` array in the agent config.

### Step 6.1: Map permission patterns

**Claude Code permissions:**

```json
{
  "permissions": {
    "allow": [
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(xelatex *)",
      "Bash(Rscript *)",
      "Bash(python3 *)"
    ]
  }
}
```

**Kiro CLI equivalent:**

```json
{
  "allowedTools": ["read", "write", "shell"]
}
```

Kiro doesn't support per-command shell restrictions in `allowedTools`. Instead:

1. **Use `allowedTools`** for broad tool categories: `["read", "write", "shell"]`
2. **Use `preToolUse` hooks** to enforce command-level restrictions:

```json
{
  "hooks": {
    "preToolUse": [
      {
        "command": ".kiro/hooks/restrict-commands.sh",
        "matcher": "shell",
        "timeout_ms": 5000
      }
    ]
  }
}
```

Where `restrict-commands.sh` checks the command against an allow-list:

```bash
#!/bin/bash
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

ALLOWED_PREFIXES=(
  "git " "xelatex " "bibtex " "Rscript " "python3 "
  "quarto " "latexmk " "pdfinfo " "ls " "mkdir "
)

for PREFIX in "${ALLOWED_PREFIXES[@]}"; do
  if [[ "$COMMAND" == "$PREFIX"* ]]; then
    exit 0
  fi
done

echo "Command not in allow-list: $COMMAND" >&2
exit 2
```

### Step 6.2: Path restrictions

Use `toolsSettings` for path-based restrictions:

```json
{
  "toolsSettings": {
    "write": {
      "allowedPaths": ["Paper/", "scripts/", "Tables/", "Figures/"]
    }
  }
}
```

---

## Section 7: MCP Servers

### What changes

Minimal changes — just the file location.

### Step 7.1: Move the config

```bash
mkdir -p .kiro/settings
cp .mcp.json .kiro/settings/mcp.json
```

Or if using a flat MCP config, wrap it:

**Claude Code (`.mcp.json`):**
```json
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres", "postgresql://..."]
    }
  }
}
```

**Kiro CLI (`.kiro/settings/mcp.json`):** — identical schema, just different path.

### Step 7.2: Register MCP servers in agents

If agents need MCP access, add `mcpServers` to the agent JSON or set `includeMcpJson: true`:

```json
{
  "name": "my-agent",
  "includeMcpJson": true,
  "tools": ["@postgres/*"]
}
```

Or inline:

```json
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres", "postgresql://..."]
    }
  }
}
```

### Step 7.3: Tool naming for MCP

MCP tools in Kiro use the `@server/tool` format:

```json
{
  "tools": ["@postgres/query", "@git/status"],
  "allowedTools": ["@postgres/*", "@git/*"]
}
```

---

## Section 8: Memory (MEMORY.md)

### What changes

Kiro has no built-in memory system. You have several alternatives.

### Option A: Steering files as memory

Create a `.kiro/steering/memory.md` file that contains persistent context:

```markdown
# Persistent Context

## User Preferences
- Prefers R over Python for statistical analysis
- Uses XeLaTeX exclusively
- Wants terse responses with no trailing summaries

## Project Decisions
| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-03-01 | Use CS design | Better for staggered treatment timing |

## Dropped Analyses
- Synthetic control: insufficient donor pool
```

### Option B: Knowledge bases

For large reference material, use Kiro's knowledge base feature:

```json
{
  "resources": [
    {
      "type": "knowledgeBase",
      "source": "file://docs/",
      "name": "project-docs",
      "description": "Project documentation and reference material",
      "indexType": "best",
      "autoUpdate": true
    }
  ]
}
```

### Option C: Conversation persistence

Use `kiro-cli chat --resume` to continue previous sessions, preserving conversational context.

---

## Section 9: Workflow Patterns

### 9.1: Worker-Critic Pattern

Claude Code's worker-critic pairs (e.g., `coder` + `coder-critic`) can be implemented in Kiro as:

**Approach: Multiple agents with swap**

Create separate agent JSONs for each role:

```
.kiro/agents/
├── orchestrator.json
├── coder.json
├── coder-critic.json
├── writer.json
├── writer-critic.json
└── ...
```

The orchestrator's prompt instructs it to:
1. Perform the work phase using its own instructions
2. Then switch perspective to the critic role
3. Or instruct the user to `/agent swap coder-critic` for independent critique

**Approach: Skills as roles**

Instead of separate agents, encode worker and critic behaviors as skills:

```
.kiro/skills/
├── code-analysis/SKILL.md      # "When asked to write analysis code..."
├── code-review/SKILL.md        # "When asked to review code quality..."
├── paper-drafting/SKILL.md     # "When asked to draft paper sections..."
├── paper-review/SKILL.md       # "When asked to review a manuscript..."
```

A single orchestrator agent loads all skills and activates the right one based on context.

### 9.2: Quality Gate Pattern

Encode quality gates in a steering file and reference it from the orchestrator:

```markdown
<!-- .kiro/steering/quality-gates.md -->
# Quality Gates

Before advancing to the next phase, verify:
- [ ] Score >= 80 (commit gate)
- [ ] All components reviewed by their critic
- [ ] Compilation succeeds with zero warnings
- [ ] No unresolved Critical issues
```

### 9.3: Plan-First Pattern

Claude Code's `EnterPlanMode` has no direct equivalent. Implement via:

1. A steering file that instructs the agent to plan before acting:
   ```markdown
   <!-- .kiro/steering/plan-first.md -->
   # Planning Protocol
   For any non-trivial task:
   1. First, outline your plan in a markdown file at quality_reports/plans/
   2. Present the plan and wait for approval
   3. Only then begin implementation
   ```

2. A skill that enforces planning:
   ```yaml
   ---
   name: plan
   description: Create an implementation plan before starting work. Use when the task is complex or ambiguous.
   ---
   # Planning Skill
   1. Analyze the request
   2. Create a plan at quality_reports/plans/YYYY-MM-DD_description.md
   3. Present to user for approval
   4. Wait for approval before proceeding
   ```

---

## Section 10: Global vs Workspace Configuration

### Claude Code

- Project config: `.claude/settings.json`, `.claude/rules/`, `.claude/skills/`, `.claude/agents/`
- User config: `~/.claude/settings.json`, `~/.claude/commands/`

### Kiro CLI

- Project config: `.kiro/steering/`, `.kiro/skills/`, `.kiro/agents/`, `.kiro/settings/`
- User config: `~/.kiro/steering/`, `~/.kiro/skills/`, `~/.kiro/agents/`, `~/.kiro/settings/`

**Priority:** Workspace (project) config takes precedence over global (user) config when names conflict.

---

## Section 11: Testing Your Migration

### Step 11.1: Validate agent configs

```bash
kiro-cli agent validate
```

### Step 11.2: List available agents

```bash
kiro-cli agent list
```

### Step 11.3: Test each agent

```bash
kiro-cli --agent orchestrator
> What agents and skills are available?
> /context show
```

### Step 11.4: Verify skill activation

In a chat session, describe a task that should trigger a skill. Confirm the right skill activates:

```
> Compile the LaTeX document Paper/main.tex
# Should activate the compile-latex skill
```

### Step 11.5: Verify hooks

Test hooks by triggering their events:

```
> Write a test file to /tmp/test.txt
# preToolUse hook should fire
# If protect-files is configured, protected paths should be blocked
```

### Step 11.6: Check MCP servers

```
> /mcp
# Should list all configured MCP servers and their status
```

---

## Quick Reference: File Location Mapping

| Component | Claude Code | Kiro CLI |
|-----------|------------|----------|
| System prompt | `CLAUDE.md` | `.kiro/steering/*.md` |
| Rules | `.claude/rules/*.md` | `.kiro/steering/*.md` |
| Skills | `.claude/skills/*/SKILL.md` | `.kiro/skills/*/SKILL.md` |
| Agents | `.claude/agents/*.md` | `.kiro/agents/*.json` |
| Hooks (config) | `.claude/settings.json` | Inside agent JSON files |
| Hook scripts | `.claude/hooks/*.sh` | `.kiro/hooks/*.sh` (or any path) |
| Permissions | `.claude/settings.json` | Agent JSON `allowedTools` |
| MCP servers | `.mcp.json` | `.kiro/settings/mcp.json` |
| Settings | `.claude/settings.json` | `kiro-cli settings` command |
| Memory | `MEMORY.md` | `.kiro/steering/memory.md` (manual) |
| Global config | `~/.claude/` | `~/.kiro/` |
