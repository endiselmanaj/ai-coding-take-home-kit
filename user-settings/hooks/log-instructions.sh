#!/bin/bash
# Claude Code InstructionsLoaded hook — logs which instruction files load and why
#
# Install:
#   cp log-instructions.sh ~/.claude/hooks/
#   chmod +x ~/.claude/hooks/log-instructions.sh
#
# Then add to ~/.claude/settings.json:
#   "InstructionsLoaded": [{
#     "matcher": "",
#     "hooks": [{
#       "type": "command",
#       "command": "~/.claude/hooks/log-instructions.sh"
#     }]
#   }]
#
# View logs:
#   tail -f /tmp/claude-rules-audit.log
#
# Requires: jq

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.file_path // "N/A"')
LOAD_REASON=$(echo "$INPUT" | jq -r '.load_reason // "N/A"')
TRIGGER=$(echo "$INPUT" | jq -r '.trigger_file_path // "N/A"')
TS=$(date +"%H:%M:%S")
echo "$TS | $LOAD_REASON | $FILE_PATH | trigger: $TRIGGER" >> /tmp/claude-rules-audit.log
exit 0
