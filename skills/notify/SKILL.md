---
name: notify
description: Send a Windows desktop notification from WSL. Use after long-running tasks complete, or whenever the user needs to be alerted while working in another window.
allowed-tools: Bash
---

# Notify

Send a Windows desktop notification (MessageBox) from WSL2 via PowerShell.

## Usage

```
/notify <message>
```

If no message is provided, default to "Task finished!".

## Instructions

When this skill is invoked:

1. Extract the message from the arguments. If no arguments provided, use "Task finished!".

2. Send a Windows MessageBox notification using the notify script:
   ```bash
   ~/.claude/scripts/notify.sh '<message>'
   ```

3. Replace `<message>` with the actual message text.

4. Confirm to the user that the notification was sent.

## Examples

```
/notify Build completed successfully
/notify Tests passed: 42/42
/notify
```

## Notes

- This uses a blocking MessageBox that stays visible until the user clicks OK
- Works from WSL2 Ubuntu by calling `powershell.exe` on the Windows side
- The command will block until the user dismisses the dialog, so this is best used at the end of a task
