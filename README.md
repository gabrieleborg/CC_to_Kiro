# Migrating Claude Code Agentic Workflows to Kiro CLI

Automated tooling to port Claude Code projects — CLAUDE.md, skills, rules, hooks, agents, MCP servers, and settings — to AWS Kiro CLI.

## Who This Is For

Teams and individuals who have built agentic workflows in Claude Code and want to replicate equivalent behavior in Kiro CLI.

## How It Works

Migration is a two-phase process:

1. **Scaffold** (`cc2kiro.sh`) — Creates `.kiro/` alongside your existing `.claude/`. Nothing is deleted. Both systems coexist while you refine the Kiro setup.
2. **Cleanup** (`cc2kiro-cleanup.sh`) — Once you've verified the migration, removes Claude Code artifacts (`.claude/`, `CLAUDE.md`, etc.). Always preview with `--dry-run` first.

## Prerequisites

- A project with Claude Code configuration (`.claude/` directory and/or `CLAUDE.md`)
- Git (the scripts don't commit anything, but you should work on a branch)
- Bash 4+

## Quick Start

### Step 1: Create a migration branch

```bash
cd /path/to/your-project
git checkout -b feat/kiro-migration
```

### Step 2: Run the scaffold

The script takes one argument: the path to your project. **You can run it from any directory** — the script resolves the target path internally.

```bash
# Recommended: use an absolute path to the script, pass your project path
~/path/to/CC_to_Kiro/migration-scripts/cc2kiro.sh /path/to/your-project

# Or cd into your project first (defaults to current directory)
cd /path/to/your-project
~/path/to/CC_to_Kiro/migration-scripts/cc2kiro.sh
```

The script prints a step-by-step log of what it creates and a summary of next steps.

### Step 3: Review and refine

The scaffold is a starting point, not a finished migration. You'll need to:

1. **Agent JSON configs** — replace generic tool placeholders (`["read", "write", "shell"]`) with actual Kiro tool identifiers
2. **Steering files** — add `inclusion:` frontmatter (`always`, `manual`, etc.)
3. **Skills** — review for Claude-specific references (tool names, env vars)
4. **Hooks** — wire into agent JSON `hooks` fields (copied but not connected)
5. **Model field** — hardcoded to `claude-sonnet-4`; adjust as needed

See **GUIDE.md** for detailed instructions on each step.

### Step 4: Validate

```bash
kiro-cli agent validate
kiro-cli --agent <agent-name>
```

### Step 5: Clean up

Once the Kiro setup is verified, remove Claude Code artifacts:

```bash
# Preview what will be deleted (nothing is removed)
~/path/to/CC_to_Kiro/migration-scripts/cc2kiro-cleanup.sh --dry-run /path/to/your-project

# Actually remove Claude Code files
~/path/to/CC_to_Kiro/migration-scripts/cc2kiro-cleanup.sh /path/to/your-project
```

The cleanup script removes: `.claude/`, `CLAUDE.md`, `MEMORY.md`, `AGENTS.md`, and `.mcp.json` (only if it was migrated to `.kiro/settings/mcp.json`).

## What Gets Migrated

| Claude Code | Kiro CLI | How |
|-------------|----------|-----|
| `CLAUDE.md` | `.kiro/steering/product.md` | Copied; split manually into `product.md`, `tech.md`, `structure.md` |
| `.claude/rules/*.md` | `.kiro/steering/*.md` | Direct copy (archive/ excluded) |
| `.claude/skills/*/SKILL.md` | `.kiro/skills/*/SKILL.md` | Copied with Claude-specific frontmatter stripped |
| `.claude/agents/*.md` | `.kiro/agents/*.json` + `prompts/*.md` | YAML frontmatter → JSON config; body → prompt file |
| `.claude/settings.json` (hooks) | `.kiro/hooks/` | Scripts copied; must be wired into agent JSON manually |
| `.claude/settings.json` (permissions) | Agent JSON `allowedTools` | Generic defaults; review per agent |
| `.mcp.json` | `.kiro/settings/mcp.json` | Direct copy |

## Repository Structure

```
├── GUIDE.md                        # Full migration guide (start here for details)
├── ARCHITECTURE_MAP.md             # Side-by-side architecture comparison
├── CHECKLIST.md                    # Migration progress tracker
├── migration-scripts/
│   ├── cc2kiro.sh                  # Phase 1: scaffold .kiro/ from .claude/
│   └── cc2kiro-cleanup.sh          # Phase 2: remove Claude Code artifacts
├── examples/
│   ├── claude-code/                # Representative Claude Code workflow
│   └── kiro-cli/                   # Equivalent Kiro CLI workflow
└── references.txt                  # Source references
```

## Deeper Reading

- **TOOL_MAPPING.md** — how to replace generic tool placeholders with actual Kiro tool names
- **GUIDE.md** — step-by-step migration instructions with examples
- **ARCHITECTURE_MAP.md** — side-by-side comparison of both systems
- **CHECKLIST.md** — track your migration progress
- **examples/** — concrete before/after examples

## License

MIT
