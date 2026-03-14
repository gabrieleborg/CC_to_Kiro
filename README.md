# Migrating Claude Code Agentic Workflows to Kiro CLI

A comprehensive guide for porting Claude Code projects — CLAUDE.md, skills, rules, hooks, agents, MCP servers, and settings — to AWS Kiro CLI.

## Who This Is For

Teams and individuals who have built agentic workflows in Claude Code and want to replicate equivalent behavior in Kiro CLI. The guide prioritizes **functional equivalence** over file-for-file correspondence: if Claude Code uses two files where Kiro needs one (or vice versa), the guide explains the mapping clearly.

## Repository Structure

```
├── GUIDE.md                        # The full migration guide (start here)
├── ARCHITECTURE_MAP.md             # Side-by-side architecture comparison
├── migration-scripts/
│   └── cc2kiro.sh                  # Automated migration scaffold script
├── examples/
│   ├── claude-code/                # Representative Claude Code workflow
│   │   ├── CLAUDE.md
│   │   ├── .claude/
│   │   │   ├── settings.json
│   │   │   ├── agents/
│   │   │   ├── skills/
│   │   │   ├── rules/
│   │   │   └── hooks/
│   └── kiro-cli/                   # Equivalent Kiro CLI workflow
│       ├── .kiro/
│       │   ├── steering/
│       │   ├── agents/
│       │   ├── skills/
│       │   └── settings/
├── references.txt                  # Source references
└── CHECKLIST.md                    # Migration checklist
```

## Quick Start

1. Read **ARCHITECTURE_MAP.md** for a high-level comparison of both systems.
2. Read **GUIDE.md** for step-by-step migration instructions.
3. Run `migration-scripts/cc2kiro.sh` to scaffold the Kiro directory structure from an existing Claude Code project.
4. Use **CHECKLIST.md** to track your migration progress.
5. Inspect `examples/` for concrete before/after examples.

## Key Concepts

| Claude Code | Kiro CLI | Notes |
|-------------|----------|-------|
| `CLAUDE.md` | `.kiro/steering/` files | Split into `product.md`, `tech.md`, `structure.md` + custom files |
| `.claude/rules/*.md` | `.kiro/steering/*.md` | Rules become steering files |
| `.claude/skills/*/SKILL.md` | `.kiro/skills/*/SKILL.md` | Nearly identical format |
| `.claude/agents/*.md` | `.kiro/agents/*.json` | Markdown → JSON configuration |
| `.claude/settings.json` (hooks) | Agent JSON `hooks` field | Hooks move into agent config |
| `.claude/settings.json` (permissions) | Agent JSON `allowedTools` | Permission allow-lists → allowedTools |
| `.mcp.json` | `.kiro/settings/mcp.json` | Different path, similar schema |

## License

MIT
