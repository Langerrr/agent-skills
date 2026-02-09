#!/usr/bin/env bash
# Send a Windows desktop notification (MessageBox) from WSL2 via PowerShell.
# Usage: notify.sh [message]
# If no message is provided, defaults to "Task finished!".

MESSAGE="${1:-Task finished!}"

# Escape single quotes for PowerShell by doubling them
MESSAGE="${MESSAGE//\'/\'\'}"

powershell.exe -Command "Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.MessageBox]::Show('${MESSAGE}', 'Claude Code', 'OK', 'Information')" > /dev/null 2>&1
