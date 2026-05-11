#!/bin/bash
# Claude Code status line — shows directory, branch, model, context, and usage
#
# A configurable status bar displayed at the bottom of Claude Code sessions.
# Shows: current directory, git branch, model name, context window usage,
# and API usage with a progress bar and pace marker.
#
# Install:
#   cp statusline-command.sh ~/.claude/statusline-command.sh
#   chmod +x ~/.claude/statusline-command.sh
#
# Then add to ~/.claude/settings.json:
#   "statusLine": {
#     "type": "command",
#     "command": "bash ~/.claude/statusline-command.sh"
#   }
#
# Configuration:
#   Create ~/.claude/statusline-config.txt to customize which elements show.
#   If the config file doesn't exist, sensible defaults are used.
#
# Config options (set to 1 to show, 0 to hide):
#   SHOW_MODEL=1           # Model name (e.g., "Opus 4.6")
#   SHOW_DIRECTORY=1       # Current directory name
#   SHOW_BRANCH=1          # Git branch
#   SHOW_CONTEXT=1         # Context window utilization %
#   CONTEXT_AS_TOKENS=0    # Show context as token count instead of %
#   SHOW_USAGE=1           # API usage % with progress bar
#   SHOW_PROGRESS_BAR=1    # Visual progress bar for usage
#   SHOW_PACE_MARKER=1     # Time-based pace marker on progress bar
#   SHOW_RESET_TIME=1      # Usage reset time
#   USE_24_HOUR_TIME=0     # 24h vs 12h time format
#   SHOW_CONTEXT_LABEL=1   # "Ctx:" prefix
#   SHOW_USAGE_LABEL=1     # "Usage:" prefix
#   SHOW_RESET_LABEL=1     # "Reset:" prefix
#   COLOR_MODE="colored"   # "colored", "monochrome", "singleColor", or "perElement"
#   SINGLE_COLOR="#00BFFF"  # Color for singleColor mode
#   SHOW_PROFILE=0         # Named profile
#   PROFILE_NAME=""        # Profile display name
#   PACE_MARKER_STEP_COLORS=1  # Color pace marker by projected usage

config_file="$HOME/.claude/statusline-config.txt"
if [ -f "$config_file" ]; then
  source "$config_file"
  show_model=$SHOW_MODEL
  show_dir=$SHOW_DIRECTORY
  show_branch=$SHOW_BRANCH
  show_context=$SHOW_CONTEXT
  context_as_tokens=$CONTEXT_AS_TOKENS
  show_usage=$SHOW_USAGE
  show_bar=$SHOW_PROGRESS_BAR
  show_pace_marker=$SHOW_PACE_MARKER
  show_reset=$SHOW_RESET_TIME
  use_24h=$USE_24_HOUR_TIME
  show_context_label=$SHOW_CONTEXT_LABEL
  show_usage_label=$SHOW_USAGE_LABEL
  show_reset_label=$SHOW_RESET_LABEL
  color_mode=$COLOR_MODE
  single_color=$SINGLE_COLOR
  show_profile=$SHOW_PROFILE
  profile_name="$PROFILE_NAME"
  pace_marker_step_colors=$PACE_MARKER_STEP_COLORS
else
  show_model=1
  show_dir=1
  show_branch=1
  show_context=1
  context_as_tokens=0
  show_usage=1
  show_bar=1
  show_pace_marker=1
  show_reset=1
  use_24h=0
  show_context_label=1
  show_usage_label=1
  show_reset_label=1
  color_mode="colored"
  single_color="#00BFFF"
  show_profile=0
  profile_name=""
  pace_marker_step_colors=1
fi

input=$(cat)
current_dir_path=$(echo "$input" | grep -o '"current_dir":"[^"]*"' | sed 's/"current_dir":"//;s/"$//')
current_dir=$(basename "$current_dir_path")
model=$(echo "$input" | grep -o '"display_name":"[^"]*"' | sed 's/"display_name":"//;s/"$//')

hex_to_ansi() {
  local hex=$1
  hex=${hex#\#}
  local r=$((16#${hex:0:2}))
  local g=$((16#${hex:2:2}))
  local b=$((16#${hex:4:2}))
  printf '\033[38;2;%d;%d;%dm' "$r" "$g" "$b"
}

RESET=$'\033[0m'

if [ "$color_mode" = "monochrome" ]; then
  BLUE="" GREEN="" GRAY="" YELLOW="" CYAN="" MAGENTA=""
  LEVEL_1="" LEVEL_2="" LEVEL_3="" LEVEL_4="" LEVEL_5=""
  LEVEL_6="" LEVEL_7="" LEVEL_8="" LEVEL_9="" LEVEL_10=""
  PACE_COMFORTABLE="" PACE_ON_TRACK="" PACE_WARMING=""
  PACE_PRESSING="" PACE_CRITICAL="" PACE_RUNAWAY=""
elif [ "$color_mode" = "singleColor" ]; then
  single_ansi=$(hex_to_ansi "$single_color")
  BLUE=$single_ansi GREEN=$single_ansi GRAY=$single_ansi
  YELLOW=$single_ansi CYAN=$single_ansi MAGENTA=$single_ansi
  LEVEL_1=$single_ansi LEVEL_2=$single_ansi LEVEL_3=$single_ansi
  LEVEL_4=$single_ansi LEVEL_5=$single_ansi LEVEL_6=$single_ansi
  LEVEL_7=$single_ansi LEVEL_8=$single_ansi LEVEL_9=$single_ansi
  LEVEL_10=$single_ansi
  PACE_COMFORTABLE=$single_ansi PACE_ON_TRACK=$single_ansi
  PACE_WARMING=$single_ansi PACE_PRESSING=$single_ansi
  PACE_CRITICAL=$single_ansi PACE_RUNAWAY=$single_ansi
else
  BLUE=$'\033[0;34m' GREEN=$'\033[0;32m' GRAY=$'\033[0;90m'
  YELLOW=$'\033[0;33m' CYAN=$'\033[0;36m' MAGENTA=$'\033[0;35m'
  LEVEL_1=$'\033[38;5;22m'  LEVEL_2=$'\033[38;5;28m'
  LEVEL_3=$'\033[38;5;34m'  LEVEL_4=$'\033[38;5;100m'
  LEVEL_5=$'\033[38;5;142m' LEVEL_6=$'\033[38;5;178m'
  LEVEL_7=$'\033[38;5;172m' LEVEL_8=$'\033[38;5;166m'
  LEVEL_9=$'\033[38;5;160m' LEVEL_10=$'\033[38;5;124m'
  PACE_COMFORTABLE=$'\033[38;5;34m' PACE_ON_TRACK=$'\033[38;5;37m'
  PACE_WARMING=$'\033[38;5;178m' PACE_PRESSING=$'\033[38;5;208m'
  PACE_CRITICAL=$'\033[38;5;160m' PACE_RUNAWAY=$'\033[38;5;135m'
fi

if [ "$pace_marker_step_colors" != "0" ] && [ "$color_mode" != "monochrome" ]; then
  PACE_COMFORTABLE=$'\033[38;5;34m' PACE_ON_TRACK=$'\033[38;5;37m'
  PACE_WARMING=$'\033[38;5;178m' PACE_PRESSING=$'\033[38;5;208m'
  PACE_CRITICAL=$'\033[38;5;160m' PACE_RUNAWAY=$'\033[38;5;135m'
fi

# Build components
dir_text=""
[ "$show_dir" = "1" ] && dir_text="${BLUE}${current_dir}${RESET}"

branch_text=""
if [ "$show_branch" = "1" ]; then
  if git rev-parse --git-dir > /dev/null 2>&1; then
    branch=$(git branch --show-current 2>/dev/null)
    [ -n "$branch" ] && branch_text="${GREEN}⎇ ${branch}${RESET}"
  fi
fi

model_text=""
[ "$show_model" = "1" ] && [ -n "$model" ] && model_text="${YELLOW}${model}${RESET}"

profile_text=""
[ "$show_profile" = "1" ] && [ -n "$profile_name" ] && profile_text="${MAGENTA}${profile_name}${RESET}"

# Context window utilization
context_text=""
if [ "$show_context" = "1" ]; then
  input_tokens=$(echo "$input" | grep -o '"input_tokens":[0-9]*' | head -1 | sed 's/"input_tokens"://')
  cache_create=$(echo "$input" | grep -o '"cache_creation_input_tokens":[0-9]*' | sed 's/"cache_creation_input_tokens"://')
  cache_read=$(echo "$input" | grep -o '"cache_read_input_tokens":[0-9]*' | sed 's/"cache_read_input_tokens"://')
  context_size=$(echo "$input" | grep -o '"context_window_size":[0-9]*' | sed 's/"context_window_size"://')

  [ -z "$input_tokens" ] && input_tokens=0
  [ -z "$cache_create" ] && cache_create=0
  [ -z "$cache_read" ] && cache_read=0

  if [ -n "$context_size" ] && [ "$context_size" -gt 0 ]; then
    current_tokens=$((input_tokens + cache_create + cache_read))
    context_pct=$((current_tokens * 100 / context_size))

    if [ "$context_pct" -le 50 ]; then
      context_color="$CYAN"
    elif [ "$context_pct" -le 75 ]; then
      context_color="$YELLOW"
    else
      context_color="$LEVEL_9"
    fi

    ctx_label=""
    [ "$show_context_label" = "1" ] && ctx_label="Ctx: "

    if [ "$context_as_tokens" = "1" ]; then
      if [ "$current_tokens" -ge 1000 ]; then
        tokens_k=$((current_tokens / 1000))
        context_text="${context_color}${ctx_label}${tokens_k}K${RESET}"
      else
        context_text="${context_color}${ctx_label}${current_tokens}${RESET}"
      fi
    else
      context_text="${context_color}${ctx_label}${context_pct}%${RESET}"
    fi
  fi
fi

# API usage (requires cache file from usage tracking app or swift script)
usage_text=""
if [ "$show_usage" = "1" ]; then
  cache_file="$HOME/.claude/.statusline-usage-cache"
  swift_result=""
  if [ -f "$cache_file" ]; then
    cache_ts=$(grep "^TIMESTAMP=" "$cache_file" 2>/dev/null | cut -d= -f2)
    now_ts=$(date +%s)
    if [ -n "$cache_ts" ]; then
      cache_age=$((now_ts - cache_ts))
      if [ "$cache_age" -lt 300 ]; then
        cache_util=$(grep "^UTILIZATION=" "$cache_file" | cut -d= -f2)
        cache_reset=$(grep "^RESETS_AT=" "$cache_file" | cut -d= -f2)
        [ -n "$cache_util" ] && swift_result="${cache_util}|${cache_reset}"
      fi
    fi
  fi

  if [ -z "$swift_result" ] && [ -f "$HOME/.claude/fetch-claude-usage.swift" ]; then
    swift_result=$(swift "$HOME/.claude/fetch-claude-usage.swift" 2>/dev/null)
  fi

  if [ $? -eq 0 ] && [ -n "$swift_result" ]; then
    utilization=$(echo "$swift_result" | cut -d'|' -f1)
    resets_at=$(echo "$swift_result" | cut -d'|' -f2)

    reset_epoch=""
    if [ -n "$resets_at" ] && [ "$resets_at" != "null" ]; then
      iso_time=$(echo "$resets_at" | sed 's/\.[0-9]*Z$//')
      reset_epoch=$(date -ju -f "%Y-%m-%dT%H:%M:%S" "$iso_time" "+%s" 2>/dev/null)
    fi

    if [ -n "$utilization" ] && [ "$utilization" != "ERROR" ]; then
      if [ "$utilization" -le 10 ]; then usage_color="$LEVEL_1"
      elif [ "$utilization" -le 20 ]; then usage_color="$LEVEL_2"
      elif [ "$utilization" -le 30 ]; then usage_color="$LEVEL_3"
      elif [ "$utilization" -le 40 ]; then usage_color="$LEVEL_4"
      elif [ "$utilization" -le 50 ]; then usage_color="$LEVEL_5"
      elif [ "$utilization" -le 60 ]; then usage_color="$LEVEL_6"
      elif [ "$utilization" -le 70 ]; then usage_color="$LEVEL_7"
      elif [ "$utilization" -le 80 ]; then usage_color="$LEVEL_8"
      elif [ "$utilization" -le 90 ]; then usage_color="$LEVEL_9"
      else usage_color="$LEVEL_10"
      fi

      progress_bar=""
      if [ "$show_bar" = "1" ]; then
        filled=$((utilization == 0 ? 0 : (utilization == 100 ? 10 : (utilization * 10 + 50) / 100)))
        [ "$filled" -lt 0 ] && filled=0; [ "$filled" -gt 10 ] && filled=10
        empty=$((10 - filled))
        progress_bar=" "
        i=0; while [ $i -lt $filled ]; do progress_bar="${progress_bar}▓"; i=$((i+1)); done
        i=0; while [ $i -lt $empty ]; do progress_bar="${progress_bar}░"; i=$((i+1)); done

        if [ "$show_pace_marker" = "1" ] && [ -n "$reset_epoch" ]; then
          now_epoch=$(date +%s)
          remaining=$((reset_epoch - now_epoch))
          if [ $remaining -gt 0 ] && [ $remaining -lt 18000 ]; then
            elapsed=$((18000 - remaining))
            marker_pos=$(( (elapsed * 10 + 9000) / 18000 ))
            [ $marker_pos -gt 9 ] && marker_pos=9; [ $marker_pos -lt 0 ] && marker_pos=0
            pace_color="$usage_color"
            if [ "$pace_marker_step_colors" != "0" ] && [ $elapsed -ge 540 ]; then
              projected=$((utilization * 18000 / elapsed))
              if [ $projected -lt 50 ]; then pace_color="$PACE_COMFORTABLE"
              elif [ $projected -lt 75 ]; then pace_color="$PACE_ON_TRACK"
              elif [ $projected -lt 90 ]; then pace_color="$PACE_WARMING"
              elif [ $projected -lt 100 ]; then pace_color="$PACE_PRESSING"
              elif [ $projected -lt 120 ]; then pace_color="$PACE_CRITICAL"
              else pace_color="$PACE_RUNAWAY"; fi
            fi
            left="${progress_bar:0:$((marker_pos + 1))}"
            right="${progress_bar:$((marker_pos + 2))}"
            progress_bar="${left}${pace_color}┃${RESET}${usage_color}${right}"
          fi
        fi
      fi

      reset_time_display=""
      if [ "$show_reset" = "1" ] && [ -n "$reset_epoch" ]; then
        epoch=$reset_epoch
        seconds_part=$((epoch % 60))
        [ "$seconds_part" -ge 30 ] && epoch=$((epoch + (60 - seconds_part))) || epoch=$((epoch - seconds_part))
        if [ "$use_24h" = "1" ]; then
          reset_time=$(date -r "$epoch" "+%H:%M" 2>/dev/null)
        else
          reset_time=$(date -r "$epoch" "+%I:%M %p" 2>/dev/null)
        fi
        [ "$show_reset_label" = "1" ] && [ -n "$reset_time" ] && reset_time_display=$(printf " → Reset: %s" "$reset_time")
        [ "$show_reset_label" != "1" ] && [ -n "$reset_time" ] && reset_time_display=$(printf " → %s" "$reset_time")
      fi

      [ "$show_usage_label" = "1" ] && usage_text="${usage_color}Usage: ${utilization}%${progress_bar}${reset_time_display}${RESET}" || usage_text="${usage_color}${utilization}%${progress_bar}${reset_time_display}${RESET}"
    else
      [ "$show_usage_label" = "1" ] && usage_text="${YELLOW}Usage: ~${RESET}" || usage_text="${YELLOW}~${RESET}"
    fi
  fi
fi

# Assemble output
output=""
separator="${GRAY} │ ${RESET}"

[ -n "$dir_text" ] && output="${dir_text}"
if [ -n "$branch_text" ]; then [ -n "$output" ] && output="${output}${separator}"; output="${output}${branch_text}"; fi
if [ -n "$model_text" ]; then [ -n "$output" ] && output="${output}${separator}"; output="${output}${model_text}"; fi
if [ -n "$profile_text" ]; then [ -n "$output" ] && output="${output}${separator}"; output="${output}${profile_text}"; fi
if [ -n "$context_text" ]; then [ -n "$output" ] && output="${output}${separator}"; output="${output}${context_text}"; fi
if [ -n "$usage_text" ]; then [ -n "$output" ] && output="${output}${separator}"; output="${output}${usage_text}"; fi

printf "%s\n" "$output"
