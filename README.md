# agent-skills

Custom skills, commands, scripts, and plugins for Claude Code.

## Structure

```
agent-skills/
├── commands/       # Account-level commands → ~/.claude/commands/
├── scripts/        # Account-level scripts → ~/.claude/scripts/
├── skills/         # Account-level skills → ~/.claude/skills/
└── settings.json   # Account-level settings template
```

## zforge Plugin (moved)

zforge is now a standalone repo: https://github.com/Langerrr/zforge

## Deployment

Account-level items are manually copied to `~/.claude/`:

```bash
cp -r commands/* ~/.claude/commands/
cp -r scripts/* ~/.claude/scripts/
cp -r skills/* ~/.claude/skills/
```
