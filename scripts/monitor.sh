#!/bin/bash
# monitor.sh — watches phase files for agent signals and liveness
# Usage: monitor.sh <phase_directory> [poll_interval_seconds] [stale_threshold_seconds]
#
# Signals (written by impl agents):
#   <!-- AGENT_SIGNAL:DONE -->
#   <!-- AGENT_SIGNAL:PAUSED -->
#   <!-- AGENT_SIGNAL:FAILED -->
#
# Liveness (detected by monitor via file modification time):
#   WORKING  — no signal but file was recently modified
#   STALE    — no signal and file hasn't been modified within threshold
#   ORPHANED — PID file exists but agent process is dead, no signal written
#
# PID tracking:
#   spawn-agent.sh writes <phase_file>.pid. If the PID file exists but the
#   process is no longer running and no signal was found, the agent is orphaned.
#
# On detection: clears agent signals, outputs structured info, exits.

set -euo pipefail

PHASE_DIR="${1:?Usage: monitor.sh <phase_directory> [poll_interval] [stale_threshold]}"
POLL_INTERVAL="${2:-30}"
STALE_THRESHOLD="${3:-300}"  # 5 minutes default

if [ ! -d "$PHASE_DIR" ]; then
    echo "ERROR: Directory not found: $PHASE_DIR"
    exit 1
fi

# Snapshot modification times at start
declare -A INITIAL_MTIMES
for f in "$PHASE_DIR"/05_*.md; do
    [ -f "$f" ] || continue
    INITIAL_MTIMES["$f"]=$(stat -c %Y "$f" 2>/dev/null || echo 0)
done

ELAPSED=0

while true; do
    sleep "$POLL_INTERVAL"
    ELAPSED=$((ELAPSED + POLL_INTERVAL))

    for f in "$PHASE_DIR"/05_*.md; do
        [ -f "$f" ] || continue

        # Check for agent signal first
        signal=$(grep -oP '(?<=<!-- AGENT_SIGNAL:)\w+' "$f" | tail -1) || true

        if [ -n "$signal" ]; then
            phase=$(basename "$f" .md)

            # Clear signal immediately to prevent re-triggering
            grep -v '<!-- AGENT_SIGNAL:' "$f" > "$f.tmp" && mv "$f.tmp" "$f"

            echo "SIGNAL:$signal PHASE:$phase FILE:$f"
            exit 0
        fi
    done

    # Check for orphaned agents (PID file exists but process dead, no signal)
    for f in "$PHASE_DIR"/05_*.md; do
        [ -f "$f" ] || continue
        PID_FILE="${f}.pid"
        [ -f "$PID_FILE" ] || continue

        AGENT_PID=$(cat "$PID_FILE" 2>/dev/null) || continue
        if [ -n "$AGENT_PID" ] && ! kill -0 "$AGENT_PID" 2>/dev/null; then
            phase=$(basename "$f" .md)
            echo "SIGNAL:ORPHANED PHASE:$phase FILE:$f PID:$AGENT_PID"
            rm -f "$PID_FILE"
            exit 0
        fi
    done

    # No signal found — check liveness after threshold
    if [ "$ELAPSED" -ge "$STALE_THRESHOLD" ]; then
        NOW=$(date +%s)
        for f in "$PHASE_DIR"/05_*.md; do
            [ -f "$f" ] || continue
            CURRENT_MTIME=$(stat -c %Y "$f" 2>/dev/null || echo 0)
            INITIAL_MTIME="${INITIAL_MTIMES[$f]:-0}"
            AGE=$((NOW - CURRENT_MTIME))

            phase=$(basename "$f" .md)

            if [ "$CURRENT_MTIME" -gt "$INITIAL_MTIME" ] && [ "$AGE" -lt "$STALE_THRESHOLD" ]; then
                echo "SIGNAL:WORKING PHASE:$phase FILE:$f LAST_MODIFIED:${AGE}s_ago"
                exit 0
            elif [ "$CURRENT_MTIME" -eq "$INITIAL_MTIME" ]; then
                # File unchanged since monitor started — could be stale
                echo "SIGNAL:STALE PHASE:$phase FILE:$f UNCHANGED_FOR:${ELAPSED}s"
                exit 0
            fi
        done

        # Reset elapsed to re-check after next threshold
        ELAPSED=0
    fi
done
