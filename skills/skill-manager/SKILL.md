---
name: skill-manager
description: Skill Manager
allowed-tools: Bash(~/.claude/scripts/skill-inventory.sh *), Read, Write, Edit, Glob, Bash(chmod +x ~/.claude/scripts/*), Bash(rm -rf ~/.claude/skills/*), Bash(rm ~/.claude/commands/*), Bash(rm ~/.claude/scripts/*)
---

# Skill Manager

Manage the inventory of account-level skills, commands, scripts, and permission rules installed under `~/.claude/`.

Arguments: $ARGUMENTS

Supported actions: `list`, `check <name>`, `install`, `update <name>`, `delete <name>`

If no action is provided, default to `list`.

## Directory Layout Reference

```
~/.claude/
├── settings.json              # Permission rules (allow/deny)
├── skills/<name>/SKILL.md     # Skills (YAML frontmatter + instructions)
├── commands/<name>.md          # Slash commands (markdown)
└── scripts/<name>.sh           # Executable scripts (called by skills/commands)
```

## Instructions

### Action: list

Display all installed skills, commands, and scripts with descriptions and permission status.

1. **Discover all components** in a single call:
   ```bash
   ~/.claude/scripts/skill-inventory.sh list
   ```

2. **Parse the output** — the script prints sections (`=== SKILLS ===`, `=== COMMANDS ===`, `=== SCRIPTS ===`, `=== SETTINGS ===`), each containing component headers (`--- <name> ---`) followed by the first lines of each file.

3. **Display** three tables:

   **Skills:** Name | Description | Path
   **Commands:** Name | Description | Path
   **Scripts:** Name | Description | Permission Rule (show "allowed" or "NO RULE")

---

### Action: check <name>

Show full details and dependency chain for a component.

1. **Fetch component data** in a single call:
   ```bash
   ~/.claude/scripts/skill-inventory.sh check <name>
   ```

2. **Parse the output** — the script prints matching sections (`=== SKILL: <name> ===`, `=== COMMAND: <name> ===`, `=== SCRIPT: <name> ===`) with full file contents, plus `=== SETTINGS ===` with permission rules.

3. **Build dependency chain** — scan file contents for references to `~/.claude/scripts/*.sh` to find skill-to-script dependencies.

4. **Display**:
   ```
   ## <name>
   Type: skill / command / script
   Files: <list>
   Permission rule: PRESENT / MISSING
   Dependency chain: e.g., notify (skill) -> notify.sh (script) -> permission rule (allowed)
   Full contents: <file contents>
   ```

   If the output contains `NOT_FOUND`, report: "No skill, command, or script found with name '<name>'."

---

### Action: install

Create a new skill, command, or script.

1. **Determine type** — If the user specified the type, use it. Otherwise help them decide:
   - **Does it need to run tools without permission prompts?** (e.g., autonomous loops calling scripts) -> **Skill** (uses `allowed-tools` to bypass prompts)
   - **Is it an instructional workflow where normal permission checks are fine?** -> **Command**
   - **Is it a standalone executable?** -> **Script**

2. **Get the name** if not provided. Validate: lowercase alphanumeric with hyphens only, no conflict with existing names.

3. **Get a short description** (one sentence).

4. **Get details** about what it should do.

5. **Ask if a backing script is needed** (for skills/commands). If yes, ask whether the script is used only by this skill/command, or also by other components (this affects permission rules in step 7).

6. **Create files** based on type:

   **Skill** (use when the skill needs `allowed-tools` to bypass permission prompts for specific tools):
   - Create `~/.claude/skills/<name>/SKILL.md`:
     ```
     ---
     name: <name>
     description: <description>
     allowed-tools: <tools that should bypass permission prompts>
     ---
     # <Title>
     ## Usage
     ## Instructions
     ## Examples
     ## Notes
     ```

   **Command** (use for instructional workflows that work with normal session tools and permission checks):
   - Create `~/.claude/commands/<name>.md` (plain markdown, use `$ARGUMENTS` for user input)

   **Script:**
   - Create `~/.claude/scripts/<name>.sh`:
     ```bash
     #!/usr/bin/env bash
     # <description>
     # Usage: <name>.sh [args]
     set -euo pipefail
     <body>
     ```
   - Run: `chmod +x ~/.claude/scripts/<name>.sh`

7. **Add permission rule** (if a script was created):
   - If the script is **only used by a skill** that lists it in `allowed-tools`: no `settings.json` rule needed — the skill handles permissions.
   - If the script is **used outside any skill** (by spawned agents, other commands, or directly): add `"Bash(~/.claude/scripts/<name>.sh *)"` to `permissions.allow` in `~/.claude/settings.json`.
   - Read `~/.claude/settings.json` before writing. Write back with 2-space indentation, preserving existing rules.

8. **Update project memory** — Glob `~/.claude/projects/*/memory/account-skills.md`. For each found, read it, add the new entry to the appropriate table, update the "Last updated" date, and write it back.

9. **Confirm** with summary of files created, permission rule status, and memory update status.

---

### Action: update <name>

Modify an existing component.

1. **Find** the component using: `~/.claude/scripts/skill-inventory.sh check <name>`

2. If the output contains `NOT_FOUND`, report error and stop.

3. **Show** current file contents from the script output.

4. **Ask what changes are needed** if not already specified.

5. **Apply changes** using Edit (prefer Edit over Write to preserve unrelated content).

6. **If script name changed**: rename file, update permission rule in settings.json, update references in skill/command files.

7. **Update project memory** — Glob for `account-skills.md`, update relevant entries.

8. **Confirm** with summary.

---

### Action: delete <name>

Remove a component and all related artifacts.

1. **Find all related files** using: `~/.claude/scripts/skill-inventory.sh check <name>`

2. If the output contains `NOT_FOUND`, report error and stop.

3. **Show what will be deleted** and ask for confirmation.

4. **Delete files**:
   - Skill: `rm -rf ~/.claude/skills/<name>/`
   - Command: `rm ~/.claude/commands/<name>.md`
   - Script: `rm ~/.claude/scripts/<name>.sh`

5. **Remove permission rule** — Read `~/.claude/settings.json`, filter out rules matching `<name>.sh`, write back.

6. **Update project memory** — Glob for `account-skills.md`, remove entries, update date.

7. **Confirm** with summary.

## Examples

```
/skill-manager
/skill-manager list
/skill-manager check notify
/skill-manager check orchestrate
/skill-manager install
/skill-manager update notify
/skill-manager delete my-old-tool
```

## Notes

- **Skill vs Command**: Use a skill when you need `allowed-tools` to bypass permission prompts for specific tools. Use a command for everything else — commands inherit all session tools with normal permission checks.
- Skills are auto-discovered from `~/.claude/skills/*/SKILL.md` — no registration needed for skills themselves, only for their backing scripts.
- Commands in `~/.claude/commands/*.md` are auto-discovered as slash commands.
- Scripts need explicit permission rules in `~/.claude/settings.json` to run without prompting.
- When editing `settings.json`, always read-then-write to avoid clobbering. Parse as JSON, modify, write back with 2-space indentation.
- Project memory files may exist in multiple project directories. Update all found.
