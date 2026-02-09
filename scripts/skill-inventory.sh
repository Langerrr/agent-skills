#!/usr/bin/env bash
# Inventory of all Claude Code account-level components
# Usage: skill-inventory.sh [list|check <name>]
set -euo pipefail

CLAUDE_DIR="${HOME}/.claude"
ACTION="${1:-list}"
NAME="${2:-}"

inventory_list() {
    echo "=== SKILLS ==="
    for f in "${CLAUDE_DIR}"/skills/*/SKILL.md; do
        [ -f "$f" ] || continue
        local dir
        dir=$(basename "$(dirname "$f")")
        echo "--- ${dir} ---"
        head -10 "$f"
        echo
    done

    echo "=== COMMANDS ==="
    for f in "${CLAUDE_DIR}"/commands/*.md; do
        [ -f "$f" ] || continue
        local name
        name=$(basename "$f" .md)
        echo "--- ${name} ---"
        head -5 "$f"
        echo
    done

    echo "=== SCRIPTS ==="
    for f in "${CLAUDE_DIR}"/scripts/*.sh; do
        [ -f "$f" ] || continue
        local name
        name=$(basename "$f" .sh)
        echo "--- ${name} ---"
        head -5 "$f"
        echo
    done

    echo "=== SETTINGS ==="
    cat "${CLAUDE_DIR}/settings.json" 2>/dev/null || echo "{}"
}

inventory_check() {
    local name="$1"
    local found=0

    if [ -f "${CLAUDE_DIR}/skills/${name}/SKILL.md" ]; then
        echo "=== SKILL: ${name} ==="
        cat "${CLAUDE_DIR}/skills/${name}/SKILL.md"
        echo
        found=1
    fi

    if [ -f "${CLAUDE_DIR}/commands/${name}.md" ]; then
        echo "=== COMMAND: ${name} ==="
        cat "${CLAUDE_DIR}/commands/${name}.md"
        echo
        found=1
    fi

    if [ -f "${CLAUDE_DIR}/scripts/${name}.sh" ]; then
        echo "=== SCRIPT: ${name} ==="
        cat "${CLAUDE_DIR}/scripts/${name}.sh"
        echo
        found=1
    fi

    echo "=== SETTINGS ==="
    cat "${CLAUDE_DIR}/settings.json" 2>/dev/null || echo "{}"

    if [ "$found" -eq 0 ]; then
        echo "NOT_FOUND: No skill, command, or script found with name '${name}'"
    fi
}

case "$ACTION" in
    list)
        inventory_list
        ;;
    check)
        if [ -z "$NAME" ]; then
            echo "ERROR: check requires a name argument"
            exit 1
        fi
        inventory_check "$NAME"
        ;;
    *)
        echo "ERROR: Unknown action '${ACTION}'. Use: list, check <name>"
        exit 1
        ;;
esac
