# Migration Checklist

Track your progress migrating from Claude Code to Kiro CLI.

---

## Phase 1: Setup

- [ ] Install Kiro CLI: `curl -fsSL https://cli.kiro.dev/install | bash`
- [ ] Verify installation: `kiro-cli doctor`
- [ ] Run scaffold script: `./migration-scripts/cc2kiro.sh /path/to/project`
- [ ] Read ARCHITECTURE_MAP.md for orientation

## Phase 2: Steering Files (CLAUDE.md + Rules)

- [ ] Split `CLAUDE.md` into `.kiro/steering/product.md`
- [ ] Split `CLAUDE.md` into `.kiro/steering/tech.md`
- [ ] Split `CLAUDE.md` into `.kiro/steering/structure.md`
- [ ] Create additional custom steering files from remaining CLAUDE.md content
- [ ] Migrate each `.claude/rules/*.md` → `.kiro/steering/*.md`
- [ ] Review steering files for Claude-specific references and update them
- [ ] (Optional) Create `AGENTS.md` as transitional bridge

## Phase 3: Skills

- [ ] Copy skill directories: `.claude/skills/*` → `.kiro/skills/*`
- [ ] Strip Claude-specific frontmatter from each SKILL.md:
  - [ ] Remove `allowed-tools`
  - [ ] Remove `argument-hint`
  - [ ] Remove `disable-model-invocation`
  - [ ] Remove `model`
- [ ] Expand `description` fields with activation keywords
- [ ] Move supporting files into `references/` subdirectories
- [ ] Update skill body text for Kiro tool names and conventions
- [ ] Verify skills activate correctly in a test session

## Phase 4: Agents

- [ ] Convert each `.claude/agents/*.md` → `.kiro/agents/*.json`
- [ ] Map tool names: `Read`→`read`, `Write/Edit`→`write`, `Bash`→`shell`
- [ ] Externalize long prompts to `.kiro/agents/prompts/*.md`
- [ ] Add `resources` arrays pointing to steering files and skills
- [ ] Set appropriate `model` values
- [ ] Configure `allowedTools` for auto-approved tools
- [ ] Validate all agent configs: `kiro-cli agent validate`
- [ ] Test each agent: `kiro-cli --agent <name>`

## Phase 5: Hooks

- [ ] Copy hook scripts to `.kiro/hooks/`
- [ ] Map event names (PreToolUse→preToolUse, etc.)
- [ ] Convert timeouts from seconds to milliseconds
- [ ] Update matcher syntax (Edit|Write→write, Bash→shell)
- [ ] Update hook scripts for Kiro STDIN format (hook_event_name, cwd fields)
- [ ] Replace `$CLAUDE_PROJECT_DIR` references
- [ ] Wire hooks into each agent's JSON `hooks` field
- [ ] Handle PreCompact hooks (no direct equivalent — use stop/agentSpawn)
- [ ] Test hook execution

## Phase 6: Permissions

- [ ] Map `permissions.allow` patterns to agent `allowedTools`
- [ ] Create command-restriction hooks if needed (for granular Bash patterns)
- [ ] Configure `toolsSettings.allowedPaths` where applicable
- [ ] Test that restricted operations are properly blocked

## Phase 7: MCP Servers

- [ ] Move `.mcp.json` → `.kiro/settings/mcp.json`
- [ ] Add `includeMcpJson: true` or inline `mcpServers` to relevant agents
- [ ] Verify MCP servers load: `/mcp` command in chat
- [ ] Test MCP tool access from agents

## Phase 8: Memory & Persistence

- [ ] Convert critical MEMORY.md entries to `.kiro/steering/memory.md`
- [ ] Set up knowledge bases for large reference material (if applicable)
- [ ] Test conversation resumption with `kiro-cli chat --resume`

## Phase 9: Validation

- [ ] Run `kiro-cli agent validate` for all agents
- [ ] Run `kiro-cli agent list` and verify all agents appear
- [ ] Test the primary workflow end-to-end
- [ ] Test skill activation for each major skill
- [ ] Test hook execution for each hook type
- [ ] Verify MCP server connectivity
- [ ] Test agent switching with `/agent swap`
- [ ] Confirm steering files load (check with `/context show`)

## Phase 10: Cleanup

- [ ] Remove `AGENTS.md` transitional bridge (if used)
- [ ] Archive or remove `.claude/` directory
- [ ] Update project README to reference Kiro CLI
- [ ] Commit the `.kiro/` directory to version control
- [ ] Share agent configs with team members
