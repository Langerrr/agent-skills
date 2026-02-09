# Claude Code Plugin System

Reference for building, installing, and managing custom Claude Code plugins.

## Plugin Structure

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json          # Plugin manifest (name, version, description)
├── commands/                 # Slash commands (markdown with YAML frontmatter)
│   └── my-command.md
├── agents/                   # Custom agents (invoked via Task tool)
│   └── my-agent.md
├── skills/                   # Auto-loaded context (injected when relevant)
│   └── my-skill/
│       ├── SKILL.md
│       └── references/       # Supporting files (loaded on demand)
├── scripts/                  # Shell scripts (called by commands/agents)
│   └── my-script.sh
└── hooks/                    # Event hooks (optional)
```

### plugin.json

```json
{
  "name": "my-plugin",
  "version": "0.1.0",
  "description": "What the plugin does",
  "author": { "name": "author" },
  "license": "MIT"
}
```

### Commands (`commands/*.md`)

Slash commands with YAML frontmatter:

```markdown
---
description: What this command does
argument-hint: <required-arg> [optional-arg]
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(specific-pattern), Task
model: opus | sonnet | haiku
---

# Command instructions (markdown)

Access arguments: $ARGUMENTS (full string), $1, $2 (positional)
Include files: @references/some-file.md
Inline shell: !`git status`
Plugin root: ${CLAUDE_PLUGIN_ROOT}
```

### Agents (`agents/*.md`)

Custom agents invoked via the Task tool from commands:

```markdown
---
name: my-plugin:agent-name
description: >
  What this agent does.

  <example>
  Context: when to use this agent
  assistant: "Example of agent being invoked"
  <commentary>Why this agent is chosen.</commentary>
  </example>
tools: Glob, Grep, Read, Write, Edit, Bash
model: sonnet
color: yellow
---

Agent instructions here.
```

- Agents are namespaced: `my-plugin:agent-name`
- The `<example>` blocks in description help Claude decide when to use the agent
- Tools are restricted to what's listed — agents can't access tools not in their list

### Skills (`skills/*/SKILL.md`)

Auto-loaded context injected when relevant to the conversation:

```markdown
---
name: my-skill-name
description: >
  When this skill should be loaded. Claude uses this description
  to decide relevance.
---

Content here is injected into context when the skill is deemed relevant.
Keep it concise — this adds to every relevant prompt.

For detailed references, put them in a references/ subdirectory
and use @references/file.md to include on demand.
```

## Installation Methods

### Session-only (development)

```bash
claude --plugin-dir /path/to/my-plugin
```

Reads directly from source — changes take effect immediately. Use while actively developing.

### Permanent (via marketplace)

#### Step 1: Create a marketplace manifest

At the root of a directory or repo containing plugins:

```json
{
  "name": "my-marketplace",
  "plugins": [
    {
      "name": "my-plugin",
      "source": "./my-plugin"
    }
  ]
}
```

Save as `marketplace.json` at the repo root.

#### Step 2: Register the marketplace (one-time)

```bash
claude plugin marketplace add /path/to/repo
```

#### Step 3: Install the plugin

```bash
claude plugin install my-plugin@my-marketplace --scope user
```

Scopes: `user` (all sessions), `project` (current project), `local` (current directory).

This copies the plugin to `~/.claude/plugins/cache/` and registers it in `settings.json`.

### Updating after changes

```bash
claude plugin marketplace update my-marketplace   # refresh marketplace index
claude plugin update my-plugin@my-marketplace      # pull latest into cache
```

Restart Claude Code for changes to take effect.

### Removing

```bash
claude plugin uninstall my-plugin@my-marketplace
```

### Other management commands

```bash
claude plugin list                              # list all installed plugins
claude plugin disable my-plugin@my-marketplace  # temporarily disable
claude plugin enable my-plugin@my-marketplace   # re-enable
claude plugin validate /path/to/my-plugin       # validate plugin structure
claude plugin marketplace list                  # list registered marketplaces
claude plugin marketplace remove my-marketplace # remove a marketplace
```

## Dev vs Production

| Scenario | Method | Changes |
|----------|--------|---------|
| Active development | `--plugin-dir` | Instant (reads source) |
| Daily use | `plugin install --scope user` | Requires `plugin update` + restart |
| Team sharing | `plugin install --scope project` | Per-project settings.json |

## zforge Installation

```bash
# Development (this repo):
claude --plugin-dir /home/lan/workspace/agent-skills/zforge

# Permanent (after marketplace.json is created):
claude plugin marketplace add /home/lan/workspace/agent-skills
claude plugin install zforge@agent-skills --scope user
```
