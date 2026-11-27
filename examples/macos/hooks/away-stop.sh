#!/bin/bash
# Stop hook. While `claude-away` is running, keep a session from ending its turn
# with a question or approval request left waiting in the app; it has to go to
# Slack instead (see "Question routing" in ~/.claude/CLAUDE.md).
set -euo pipefail

AWAY_FLAG="$HOME/.claude/away" # written by ~/.local/bin/claude-away, holds its PID

INPUT=$(cat)

# The session is already continuing because of this hook: let the turn end.
if jq -e '.stop_hook_active == true' <<<"$INPUT" >/dev/null 2>&1; then
  exit 0
fi

pid=$(cat "$AWAY_FLAG" 2>/dev/null || true)
[[ -n "$pid" ]] || exit 0
ps -p "$pid" -o command= 2>/dev/null | grep -q "claude-away" || exit 0

REASON='Away mode is on. If this turn ends with a question or a request for approval, do not end it: post it to Slack and wait, per "Question routing" in ~/.claude/CLAUDE.md. If you just paused after an unanswered approval, or nothing is waiting on the user, end the turn now.'

jq -n --arg reason "$REASON" '{decision: "block", reason: $reason}'
