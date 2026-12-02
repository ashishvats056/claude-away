#!/bin/bash
# PreToolUse hook for Slack send-message tools.
# While `claude-away` is NOT running, block new questions to the away-mode
# channel, so a session that was in away mode earlier asks in the app again.
# Thread replies are let through, so open threads can still be closed out.
set -euo pipefail

AWAY_FLAG="$HOME/.claude/away" # written by ~/.local/bin/claude-away, holds its PID
CHANNEL_ID="{{CHANNEL_ID}}" # the away-mode questions channel

INPUT=$(cat)

# Only new top-level posts to the questions channel are checked.
printf '%s' "$INPUT" | grep -Eq "\"channel_id\"[[:space:]]*:[[:space:]]*\"$CHANNEL_ID\"" || exit 0
if printf '%s' "$INPUT" | grep -Eq '"thread_ts"[[:space:]]*:[[:space:]]*"[0-9]'; then
  exit 0
fi

pid=$(cat "$AWAY_FLAG" 2>/dev/null || true)
if [[ -n "$pid" ]] && ps -p "$pid" -o command= 2>/dev/null | grep -q "claude-away"; then
  exit 0 # away mode is on: posting is the point
fi

# Keep REASON free of double quotes and backslashes: it is printed straight into JSON.
REASON='Away mode is off now: claude-away is not running, so the user is back. Do not post questions to Slack. Ask in the app as usual (the AskUserQuestion card, or in chat). Replies in threads that are still open are allowed.'

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$REASON"
