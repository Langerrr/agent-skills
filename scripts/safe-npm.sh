#!/bin/bash
# safe-npm.sh — backward-compatible wrapper, delegates to safe-run.sh
# Usage: safe-npm.sh <npm-args...>
exec "$(dirname "$0")/safe-run.sh" npm npm "$@"
