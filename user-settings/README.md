# User-Level Settings

These files go in your **personal** `~/.claude/` directory, not in the project repo. They apply to all your Claude Code sessions across every project.

## What's here

```
user-settings/
├── settings.json              # ~/.claude/settings.json — permissions, hooks, plugins, statusline
├── statusline-command.sh      # ~/.claude/statusline-command.sh — configurable status bar
├── hooks/
│   ├── validate-bash.sh       # ~/.claude/hooks/ — blocks dangerous shell commands
│   └── log-instructions.sh    # ~/.claude/hooks/ — logs which instruction files load
└── notifications/
    └── notify.sh              # ~/.claude/notifications/ — cross-platform desktop notifications
```

## Quick install

```bash
# Back up existing settings
cp ~/.claude/settings.json ~/.claude/settings.json.bak 2>/dev/null

# Copy settings (or merge with your existing file)
cp settings.json ~/.claude/settings.json

# Install hooks
mkdir -p ~/.claude/hooks
cp hooks/validate-bash.sh ~/.claude/hooks/
cp hooks/log-instructions.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh

# Install notifications
mkdir -p ~/.claude/notifications
cp notifications/notify.sh ~/.claude/notifications/
chmod +x ~/.claude/notifications/notify.sh

# Install status line
cp statusline-command.sh ~/.claude/statusline-command.sh
chmod +x ~/.claude/statusline-command.sh

# Install Superpowers plugin (in Claude Code)
# /plugin marketplace add obra/superpowers-marketplace
# /plugin install superpowers@superpowers-marketplace
```

---

## What each file does

### settings.json

**Permissions — deny list** (blocked entirely):
- `rm -rf` on system paths (`/`, `~`, `/etc`, `/usr`, `/var`, `/home`, `/Users`, `/System`, `/Library`)
- `rm -rf .git` (prevent accidental repo destruction)
- `sudo rm`, `sudo -s`, `sudo su` (privilege escalation)
- `chmod 777` on root or home directories
- `mkfs`, `dd if=/dev/`, `shutdown`, `reboot` (system destruction)
- `kill -9 -1`, `killall -9` (mass process killing)

**Hooks** (wired to the scripts below):
- `PreToolUse` on `Bash` → `validate-bash.sh`
- `Notification` → `notify.sh`
- `InstructionsLoaded` → `log-instructions.sh`

**Status line** → `statusline-command.sh`

**Plugins** → Superpowers enabled + marketplace registered

---

### hooks/validate-bash.sh

Runs before every Bash command Claude executes. Catches dangerous patterns that bypass the static deny list:

| Check | What it blocks |
|-------|---------------|
| Recursive delete on system paths | `rm -rf /etc`, `rm -fr /usr`, etc. |
| Fork bombs | `:(){ :\|:& };:` and variants |
| Pipe to shell | `curl ... \| bash`, `wget ... \| sh` |
| Direct disk writes | `dd of=/dev/sda`, `> /dev/nvme0` |
| Chmod 777 on sensitive paths | `chmod -R 777 /`, `chmod 777 ~` |
| Environment exfiltration | `env \| curl`, `printenv \| nc` |
| SSH key access | `cat ~/.ssh/id_rsa`, `cp .ssh/id_ed25519` |
| Credential/history access | `cat .bash_history`, `cat .aws/credentials` |
| Kernel module operations | `insmod`, `rmmod`, `modprobe` |
| Security service manipulation | `systemctl stop firewalld`, `systemctl disable ufw` |

**Safe project directory**: edit the script and set `SAFE_PROJECT_DIR` to allow `rm` operations inside your projects:
```bash
SAFE_PROJECT_DIR="$HOME/projects"
```

**Requires**: `jq` (`brew install jq` / `apt install jq`)

---

### hooks/log-instructions.sh

Logs which CLAUDE.md, rules, and skills files load during a session, and what triggered them. Useful for debugging skill loading issues.

**View logs**: `tail -f /tmp/claude-rules-audit.log`

**Requires**: `jq`

---

### notifications/notify.sh

Sends OS-native desktop notifications when Claude needs input, completes a task, or hits an error.

| OS | Method |
|----|--------|
| macOS | `terminal-notifier` (if installed) or `osascript` |
| Linux | `notify-send`, `zenity`, or `wall` |
| Windows | PowerShell `BurntToast` or built-in balloons |

Notifications are also logged to `~/.claude/logs/notifications.log` if the directory exists.

**Test it**: `echo "test" | ~/.claude/notifications/notify.sh test`

---

### statusline-command.sh

A configurable status bar showing directory, git branch, model, context window usage, and API usage with a color-coded progress bar.

**Elements** (all togglable):
- Current directory name
- Git branch
- Model name (e.g., "Opus 4.6")
- Context window utilization (% or token count)
- API usage % with 10-segment progress bar
- Pace marker (time-based position indicator on the progress bar)
- Usage reset time

**Color modes**: `colored` (default), `monochrome`, `singleColor`, `perElement`

**Configure**: create `~/.claude/statusline-config.txt`:
```
SHOW_MODEL=1
SHOW_DIRECTORY=1
SHOW_BRANCH=1
SHOW_CONTEXT=1
SHOW_USAGE=1
SHOW_PROGRESS_BAR=1
SHOW_PACE_MARKER=1
SHOW_RESET_TIME=1
COLOR_MODE="colored"
```

**Note**: API usage display requires either a usage cache file (`~/.claude/.statusline-usage-cache`) or a Swift fetcher script (`~/.claude/fetch-claude-usage.swift`). Without these, context and model info will still display.

---

## Customization

### Adding allowed commands

```json
"allow": [
  "WebSearch",
  "WebFetch",
  "Bash(npm run dev:*)",
  "Bash(docker compose:*)"
]
```

### Adding more plugins

```json
"enabledPlugins": {
  "superpowers@superpowers-marketplace": true,
  "your-plugin@your-marketplace": true
}
```

### Merging with existing settings

If you already have a `~/.claude/settings.json`, merge carefully — don't replace. Arrays (`allow`, `deny`) should be combined, not overwritten. Hook arrays should be merged too.
