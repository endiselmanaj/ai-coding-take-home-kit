#!/bin/bash
# Claude Code PreToolUse hook for validating bash commands
# Blocks dangerous commands that bypass the static deny list in settings.json
#
# Install:
#   mkdir -p ~/.claude/hooks
#   cp validate-bash.sh ~/.claude/hooks/validate-bash.sh
#   chmod +x ~/.claude/hooks/validate-bash.sh
#
# Then add to ~/.claude/settings.json:
#   "hooks": {
#     "PreToolUse": [{
#       "matcher": "Bash",
#       "hooks": [{
#         "type": "command",
#         "command": "~/.claude/hooks/validate-bash.sh",
#         "statusMessage": "Validating command safety..."
#       }]
#     }]
#   }
#
# Requires: jq (brew install jq / apt install jq)

# Read the hook input from stdin
INPUT=$(cat)

# Extract the command from the JSON input
# Format: {"tool_name": "Bash", "tool_input": {"command": "..."}}
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# If no command found, allow (not a Bash tool call or malformed input)
if [ -z "$COMMAND" ]; then
    exit 0
fi

# Function to block with message
block() {
    echo "BLOCKED: $1"
    echo "Command: $COMMAND"
    exit 2
}

# =============================================================================
# SAFE PATH ALLOWLIST
# Set this to your projects directory to allow rm operations inside it.
# Leave empty to block all recursive deletes on absolute paths.
# =============================================================================
SAFE_PROJECT_DIR=""
# Example: SAFE_PROJECT_DIR="/Users/yourname/projects"
# Example: SAFE_PROJECT_DIR="$HOME/code"

# =============================================================================
# DANGEROUS PATTERN CHECKS
# =============================================================================

# 1. Recursive delete targeting system paths
if echo "$COMMAND" | grep -qE 'rm\s+(-[rRf]+\s+)+[/~]' ||
   echo "$COMMAND" | grep -qE 'rm\s+--recursive\s+--force\s+[/~]' ||
   echo "$COMMAND" | grep -qE 'rm\s+--force\s+--recursive\s+[/~]'; then
    # Allow paths inside the safe project directory (if configured)
    if [ -n "$SAFE_PROJECT_DIR" ] && echo "$COMMAND" | grep -qF "$SAFE_PROJECT_DIR/"; then
        : # safe — inside configured project directory
    elif echo "$COMMAND" | grep -qE 'rm\s+.*\s+/($|[^.]|etc|usr|var|home|Users|System|Library|bin|sbin|opt)'; then
        block "Recursive delete targeting system directory"
    fi
fi

# 2. Fork bombs and similar patterns
if echo "$COMMAND" | grep -qE ':\(\)\s*\{' ||
   echo "$COMMAND" | grep -qE '\|\s*:\s*&' ||
   echo "$COMMAND" | grep -qE '\$\(\s*:\s*\)\s*\|'; then
    block "Fork bomb or recursive shell pattern detected"
fi

# 3. Pipe to shell patterns (curl/wget piped to sh/bash)
if echo "$COMMAND" | grep -qE '(curl|wget)\s+.*\|\s*(sh|bash|zsh|ksh)' ||
   echo "$COMMAND" | grep -qE '(curl|wget)\s+.*\|\s*sudo\s*(sh|bash|zsh|ksh)'; then
    block "Pipe to shell pattern - download and execute is dangerous"
fi

# 4. Direct disk writes
if echo "$COMMAND" | grep -qE '>\s*/dev/(sd|hd|nvme|disk)' ||
   echo "$COMMAND" | grep -qE 'dd\s+.*of=/dev/(sd|hd|nvme|disk)'; then
    block "Direct disk write detected"
fi

# 5. Chmod 777 on sensitive paths
if echo "$COMMAND" | grep -qE 'chmod\s+(-R\s+)?777\s+[/~]' ||
   echo "$COMMAND" | grep -qE 'chmod\s+777\s+-R\s+[/~]'; then
    block "chmod 777 on root or home directory"
fi

# 6. Environment variable exfiltration attempts
if echo "$COMMAND" | grep -qE 'env\s*\|\s*(curl|wget|nc|netcat)' ||
   echo "$COMMAND" | grep -qE 'printenv\s*\|\s*(curl|wget|nc|netcat)'; then
    block "Environment variable exfiltration attempt"
fi

# 7. SSH key operations
if echo "$COMMAND" | grep -qE '(cat|cp|mv|rm).*(/\.ssh/|\.ssh/).*id_(rsa|ed25519|ecdsa)'; then
    block "SSH key file operation detected"
fi

# 8. History and credential file access
if echo "$COMMAND" | grep -qE '(cat|cp|head|tail|less|more).*(/\.(bash_history|zsh_history|credentials|aws/credentials|netrc))'; then
    block "Credential or history file access detected"
fi

# 9. Kernel module operations
if echo "$COMMAND" | grep -qE '(insmod|rmmod|modprobe)\s+'; then
    block "Kernel module operation detected"
fi

# 10. System service manipulation (disabling security services)
if echo "$COMMAND" | grep -qE 'systemctl\s+(disable|mask|stop)\s+(firewalld|ufw|iptables|apparmor|selinux)'; then
    block "Security service manipulation detected"
fi

# Command passed all checks
exit 0
