#!/bin/bash
# Claude Code notification handler — cross-platform desktop notifications
#
# Sends OS-native notifications when Claude needs input, completes a task,
# or encounters an error. Works on macOS, Linux, and Windows (WSL/Git Bash).
#
# Install:
#   mkdir -p ~/.claude/notifications
#   cp notify.sh ~/.claude/notifications/
#   chmod +x ~/.claude/notifications/notify.sh
#
# Then add to ~/.claude/settings.json:
#   "Notification": [{
#     "matcher": "",
#     "hooks": [{
#       "type": "command",
#       "command": "~/.claude/notifications/notify.sh notification"
#     }]
#   }]
#
# macOS: uses terminal-notifier (if installed) or osascript
# Linux: uses notify-send, zenity, or wall
# Windows: uses PowerShell BurntToast or built-in notifications

HOOK_TYPE=${CLAUDE_HOOK_TYPE:-$1}
STATUS=${2:-"completed"}
PROJECT_NAME=${3:-$(basename "$PWD")}

case "$HOOK_TYPE" in
    "stop")
        TITLE="Claude Code"
        SUBTITLE="Task Complete - $PROJECT_NAME"
        MESSAGE="Your task has been completed successfully!"
        SOUND="Glass"
        ;;
    "notification")
        TITLE="Claude Code"
        SUBTITLE="Input Required - $PROJECT_NAME"
        MESSAGE="Claude needs your input to continue"
        SOUND="Ping"
        ;;
    "error"|"failed")
        TITLE="Claude Code"
        SUBTITLE="Error - $PROJECT_NAME"
        MESSAGE="An error occurred during task execution"
        SOUND="Basso"
        ;;
    "test")
        TITLE="Claude-Notify Test"
        SUBTITLE="$PROJECT_NAME"
        MESSAGE="Notifications are working correctly!"
        SOUND="Glass"
        ;;
    *)
        TITLE="Claude Code"
        SUBTITLE="Status Update - $PROJECT_NAME"
        MESSAGE="Task status: $STATUS"
        SOUND="Pop"
        ;;
esac

detect_os() {
    case "$(uname -s)" in
        Darwin*)    echo "macos" ;;
        Linux*)     echo "linux" ;;
        CYGWIN*|MINGW*|MSYS*) echo "windows" ;;
        *)          echo "unknown" ;;
    esac
}

send_macos_notification() {
    if command -v terminal-notifier &> /dev/null; then
        terminal-notifier \
            -title "$TITLE" \
            -subtitle "$SUBTITLE" \
            -message "$MESSAGE" \
            -sound "$SOUND" \
            -group "claude-notify-$PROJECT_NAME" \
            2>/dev/null
    else
        osascript -e "display notification \"$MESSAGE\" with title \"$TITLE\" subtitle \"$SUBTITLE\" sound name \"$SOUND\"" 2>/dev/null
    fi
}

send_linux_notification() {
    if command -v notify-send &> /dev/null; then
        notify-send "$TITLE" "$MESSAGE" \
            --urgency=normal \
            --app-name="Claude-Notify" \
            --icon=dialog-information \
            2>/dev/null
    elif command -v zenity &> /dev/null; then
        zenity --notification \
            --text="$TITLE\n$MESSAGE" \
            2>/dev/null
    else
        echo "[$TITLE] $MESSAGE" | wall 2>/dev/null
    fi
}

send_windows_notification() {
    if command -v powershell &> /dev/null; then
        powershell -Command "
            if (Get-Module -ListAvailable -Name BurntToast) {
                New-BurntToastNotification -Text '$TITLE', '$MESSAGE'
            } else {
                Add-Type -AssemblyName System.Windows.Forms
                \$notification = New-Object System.Windows.Forms.NotifyIcon
                \$notification.Icon = [System.Drawing.SystemIcons]::Information
                \$notification.BalloonTipIcon = 'Info'
                \$notification.BalloonTipTitle = '$TITLE'
                \$notification.BalloonTipText = '$MESSAGE'
                \$notification.Visible = \$true
                \$notification.ShowBalloonTip(10000)
            }
        " 2>/dev/null
    elif command -v msg &> /dev/null; then
        msg "%USERNAME%" "$TITLE: $MESSAGE" 2>/dev/null
    fi
}

OS=$(detect_os)
case "$OS" in
    macos)   send_macos_notification ;;
    linux)   send_linux_notification ;;
    windows) send_windows_notification ;;
    *)       echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

LOG_DIR="$HOME/.claude/logs"
if [ -d "$LOG_DIR" ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$PROJECT_NAME] $TITLE - $SUBTITLE: $MESSAGE" >> "$LOG_DIR/notifications.log"
fi

exit 0
