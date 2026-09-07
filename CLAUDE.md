# CLAUDE.md — Agent Skills

Source repository for Claude Code customizations: skills, commands, scripts, settings, and plugins.

## Structure

| Directory | Description |
|-----------|-------------|
| `commands/` | Account-level commands (copied to `~/.claude/commands/`) |
| `scripts/` | Account-level scripts (copied to `~/.claude/scripts/`) |
| `skills/` | Account-level skills (copied to `~/.claude/skills/`) |
| `settings.json` | Account-level settings template |
## zforge Plugin (moved)

zforge is now a standalone repo: https://github.com/Langerrr/zforge

## Components

- **Skills** (`skills/`): `notify` (Windows notification), `skill-manager`, `memory-cleanup` (audit and consolidate `~/.claude/**/memory/`)
- **Commands** (`commands/`): Slash commands, inherit session tools
- **Scripts** (`scripts/`): `safe-run.sh` (mutex wrapper), `safe-npm.sh` (legacy wrapper), `notify.sh`, `skill-inventory.sh`

## Skill vs Command

- **Skill**: Use when you need `allowed-tools` to bypass permission prompts. YAML frontmatter, supporting files directory.
- **Command**: Use for everything else. Inherits session tools with normal permissions.

## Adding a New Component

1. Create the file in the appropriate directory
2. Add allow rule to `settings.json` for any scripts: `"Bash(~/.claude/scripts/<name>.sh *)"`
3. Deploy to `~/.claude/` (see below)

## Deployment

Account-level items (`commands/`, `scripts/`, `skills/`, `settings.json`) are manually copied to `~/.claude/`.
