# CLAUDE.md — Agent Skills

Source repository for Claude Code customizations: skills, commands, scripts, settings, and plugins.

## Structure

| Directory | Description |
|-----------|-------------|
| `commands/` | Account-level commands (copied to `~/.claude/commands/`) |
| `scripts/` | Account-level scripts (copied to `~/.claude/scripts/`) |
| `skills/` | Account-level skills (copied to `~/.claude/skills/`) |
| `settings.json` | Account-level settings template |
| `zforge/` | Claude Code plugin — template-aware development workflow |

## zforge Plugin

Custom plugin providing interactive planning, multi-reviewer code review, progress tracking, and autonomous multi-phase feature orchestration.

### Load it

```bash
claude --plugin-dir /home/lan/workspace/agent-skills/zforge
```

### Commands

| Command | Description |
|---------|-------------|
| `/plan <name> [--spec file]` | Interactive planning with deep single-thread architecture design |
| `/compare <name>` | Parallel architecture comparison with different trade-off focuses |
| `/plan-status` | Feature plan status for current workspace |
| `/review [scope]` | Multi-reviewer code review with two-stage verification (confidence >= 80) |
| `/track <name>` | Show/update feature progress |
| `/feature-resume <name>` | Resume implementation on an existing feature |
| `/feature-orchestrate <name>` | Autonomous multi-phase execution with signal monitoring |

### Agents

| Agent | Purpose |
|-------|---------|
| `code-architect` | Parallel architecture proposals with different trade-off focuses |
| `code-reviewer` | 4-focus review (simplicity, bugs, conventions, history) + Haiku verification |
| `phase-agent` | Isolated phase implementation — reads/writes only its own phase file |

### Template

Plans are written to `docs/{feature_name}/` in the target project (not `.claude/`). Core files: `00_design_spec.md`, `01_context.md`, `02_plan.md`, `05_progress_overview.md`, plus per-phase progress files in `05_progress/`.

### Signal Protocol

Agents signal completion via timestamped HTML comments: `<!-- AGENT_SIGNAL:DONE T:{timestamp} PID:{pid} -->`. Monitor validates freshness and PID origin to prevent stale signal issues.

## Deployment

Account-level items (`commands/`, `scripts/`, `skills/`, `settings.json`) are manually copied to `~/.claude/`. The zforge plugin is loaded via `--plugin-dir` at launch.
