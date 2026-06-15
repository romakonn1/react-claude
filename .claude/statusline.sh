#!/bin/bash
# Claude Code statusline matching this spec:
#   - model icon and name
#   - context usage bar with percentage
#   - input/output token counts (in:X out:Y)
#   - 5-hour rate limit usage bar with percentage
#   - 7-day rate limit usage bar with percentage
#   - current directory/project name
#   - current git branch (colored)
#   - second line: current permission mode
#     (e.g. "plan mode on (shift+tab to cycle)")
#
# Install:
#   1. Save to ~/.claude/statusline.sh
#   2. chmod +x ~/.claude/statusline.sh
#   3. Add to ~/.claude/settings.json:
#        "statusLine": { "type": "command", "command": "~/.claude/statusline.sh", "padding": 0 }
#
# Requires: jq, git
#
# NOTE: rate_limits.{five_hour,seven_day} only appear for Claude.ai Pro/Max
# subscribers, and only after the first API response in a session. Until
# then, those segments show an empty bar and "n/a".

input=$(cat)

# ---------- config ----------
CTX_BAR_WIDTH=8
RATE_BAR_WIDTH=8

# ---------- colors ----------
RESET=$'\033[0m'
DIM=$'\033[2m'
BOLD=$'\033[1m'
CYAN=$'\033[36m'
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
BLUE=$'\033[34m'
RED=$'\033[31m'
GRAY=$'\033[90m'
MAGENTA=$'\033[35m'

# ---------- helpers ----------
fmt_tokens() {
  local n=$1
  if [ -z "$n" ] || [ "$n" = "null" ]; then echo "0"; return; fi
  if [ "$n" -ge 1000 ]; then
    awk -v n="$n" 'BEGIN { printf "%.1fk", n/1000 }'
  else
    echo "$n"
  fi
}

bar() {
  # bar <percent|empty> <width> <color>
  local pct=$1 width=$2 color=$3
  pct=${pct%.*}
  if [ -z "$pct" ]; then
    local out="${GRAY}"
    for ((i=0; i<width; i++)); do out+="░"; done
    out+="${RESET}"
    echo "$out"
    return
  fi
  local filled=$(( pct * width / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  local empty=$(( width - filled ))
  local out="${color}"
  for ((i=0; i<filled; i++)); do out+="█"; done
  out+="${GRAY}"
  for ((i=0; i<empty; i++)); do out+="░"; done
  out+="${RESET}"
  echo "$out"
}

jqr() { echo "$input" | jq -r "$1" 2>/dev/null; }

# ---------- parse JSON ----------
MODEL_DISPLAY=$(jqr '.model.display_name // "Claude"')

CTX_PCT_RAW=$(jqr '.context_window.used_percentage // empty')
CTX_PCT=$(echo "$CTX_PCT_RAW" | cut -d. -f1)

IN_TOK=$(jqr '.context_window.total_input_tokens // empty')
OUT_TOK=$(jqr '.context_window.total_output_tokens // empty')

FIVE_H_PCT=$(jqr '.rate_limits.five_hour.used_percentage // empty' | cut -d. -f1)
SEVEN_D_PCT=$(jqr '.rate_limits.seven_day.used_percentage // empty' | cut -d. -f1)

CWD=$(jqr '.workspace.current_dir // .cwd // "."')
PROJECT_DIR=$(jqr '.workspace.project_dir // .cwd // "."')
PROJECT_NAME=$(basename "$PROJECT_DIR")
PERMISSION_MODE=$(jqr '.permission_mode // .permissionMode // empty')

# git branch
BRANCH=""
if git -C "$CWD" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  BRANCH=$(git -C "$CWD" branch --show-current 2>/dev/null)
fi

# ---------- model icon/color ----------
case "$MODEL_DISPLAY" in
  *Opus*)   DOT="${MAGENTA}●${RESET}" ;;
  *Sonnet*) DOT="${YELLOW}●${RESET}" ;;
  *Haiku*)  DOT="${GREEN}●${RESET}" ;;
  *Fable*)  DOT="${CYAN}●${RESET}" ;;
  *)        DOT="${CYAN}●${RESET}" ;;
esac

# ---------- line 1 ----------
LINE1="${DOT} ${BOLD}${MODEL_DISPLAY}${RESET}"

if [ -n "$CTX_PCT" ]; then
  LINE1+=" ${DIM}|${RESET} ctx $(bar "$CTX_PCT" "$CTX_BAR_WIDTH" "$GREEN") ${CTX_PCT}%"
else
  LINE1+=" ${DIM}|${RESET} ctx $(bar "" "$CTX_BAR_WIDTH" "$GREEN") n/a"
fi

LINE1+=" ${DIM}|${RESET} in:$(fmt_tokens "$IN_TOK") out:$(fmt_tokens "$OUT_TOK")"

if [ -n "$FIVE_H_PCT" ]; then
  LINE1+=" ${DIM}|${RESET} 5h $(bar "$FIVE_H_PCT" "$RATE_BAR_WIDTH" "$CYAN") ${FIVE_H_PCT}%"
else
  LINE1+=" ${DIM}|${RESET} 5h $(bar "" "$RATE_BAR_WIDTH" "$CYAN") n/a"
fi

if [ -n "$SEVEN_D_PCT" ]; then
  LINE1+=" ${DIM}|${RESET} 7d $(bar "$SEVEN_D_PCT" "$RATE_BAR_WIDTH" "$CYAN") ${SEVEN_D_PCT}%"
else
  LINE1+=" ${DIM}|${RESET} 7d $(bar "" "$RATE_BAR_WIDTH" "$CYAN") n/a"
fi

LINE1+=" ${DIM}|${RESET} ${BLUE}${PROJECT_NAME}${RESET}"
if [ -n "$BRANCH" ]; then
  LINE1+=" ${DIM}|${RESET} ${GREEN}${BRANCH}${RESET}"
fi

echo "$LINE1"

# ---------- line 2: permission mode ----------
case "$PERMISSION_MODE" in
  plan)
    echo "${YELLOW}plan mode on  (shift+tab to cycle)${RESET}"
    ;;
  acceptEdits)
    echo "${GREEN}auto-accept edits on  (shift+tab to cycle)${RESET}"
    ;;
  bypassPermissions)
    echo "${RED}bypass permissions on  (shift+tab to cycle)${RESET}"
    ;;
  *)
    echo "${DIM}default mode  (shift+tab to cycle)${RESET}"
    ;;
esac
