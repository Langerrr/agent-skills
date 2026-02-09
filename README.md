# agent-skills

Custom skills, commands, scripts, and plugins for Claude Code.

## Structure

```
agent-skills/
├── commands/       # Account-level commands → ~/.claude/commands/
├── scripts/        # Account-level scripts → ~/.claude/scripts/
├── skills/         # Account-level skills → ~/.claude/skills/
├── settings.json   # Account-level settings template
└── zforge/         # Claude Code plugin (loaded via --plugin-dir)
```

## zforge Plugin

Template-aware development workflow plugin. Provides interactive planning, multi-reviewer code review, progress tracking, and autonomous multi-phase feature orchestration.

```bash
claude --plugin-dir /path/to/agent-skills/zforge
```

Commands: `/zplan`, `/zplan-status`, `/zreview`, `/ztrack`, `/zfeature-resume`, `/zfeature-orchestrate`

See [zforge/README.md](zforge/README.md) for full documentation.

## Deployment

Account-level items are manually copied to `~/.claude/`:

```bash
cp -r commands/* ~/.claude/commands/
cp -r scripts/* ~/.claude/scripts/
cp -r skills/* ~/.claude/skills/
```

The zforge plugin is loaded at launch with `--plugin-dir` — no copying needed.
