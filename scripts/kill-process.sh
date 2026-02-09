#!/bin/bash
# kill-process.sh — Kill a process by PID or PID file
# Usage: kill-process.sh <pid|pid_file> [signal]
#
# Arguments:
#   pid|pid_file  A numeric PID or path to a file containing a PID
#   signal        (Optional) Signal to send, default: TERM then KILL after 5s
#
# Examples:
#   kill-process.sh 12345
#   kill-process.sh path/to/phase_file.md.pid
#   kill-process.sh 12345 9          # send SIGKILL immediately

set -euo pipefail

TARGET="${1:?Usage: kill-process.sh <pid|pid_file> [signal]}"
SIGNAL="${2:-}"

PID_FILE=""

# Determine if target is a PID file or a numeric PID
if [[ "$TARGET" =~ ^[0-9]+$ ]]; then
    PID="$TARGET"
else
    # It's a file path
    PID_FILE="$TARGET"
    if [ ! -f "$PID_FILE" ]; then
        echo "PID file not found: $PID_FILE"
        exit 0
    fi
    PID="$(cat "$PID_FILE" 2>/dev/null | tr -d '[:space:]')"
    if [ -z "$PID" ] || ! [[ "$PID" =~ ^[0-9]+$ ]]; then
        echo "Invalid PID in file: $PID_FILE"
        rm -f "$PID_FILE"
        exit 0
    fi
fi

# Check if process is alive
if ! kill -0 "$PID" 2>/dev/null; then
    echo "Process $PID is not running"
    [ -n "$PID_FILE" ] && rm -f "$PID_FILE"
    exit 0
fi

# Send signal
if [ -n "$SIGNAL" ]; then
    kill -"$SIGNAL" "$PID" 2>/dev/null || true
    echo "Sent signal $SIGNAL to PID $PID"
else
    # Graceful: SIGTERM, wait up to 5s, then SIGKILL
    kill -TERM "$PID" 2>/dev/null || true
    echo "Sent SIGTERM to PID $PID, waiting up to 5s..."
    for i in $(seq 1 10); do
        if ! kill -0 "$PID" 2>/dev/null; then
            echo "Process $PID terminated"
            [ -n "$PID_FILE" ] && rm -f "$PID_FILE"
            exit 0
        fi
        sleep 0.5
    done
    # Still alive — force kill
    kill -KILL "$PID" 2>/dev/null || true
    echo "Sent SIGKILL to PID $PID"
fi

# Clean up PID file
[ -n "$PID_FILE" ] && rm -f "$PID_FILE"
exit 0
