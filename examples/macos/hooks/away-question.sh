#!/bin/bash
# PreToolUse hook for AskUserQuestion.
# While `claude-away` is running, deny the question card (it blocks until
# answered in the app) and point the session at the "Question routing" steps in
# ~/.claude/CLAUDE.md: ask on Slack, which pushes to the user's phone.
# Otherwise let the card through.
set -euo pipefail

AWAY_FLAG="$HOME/.claude/away" # written by ~/.local/bin/claude-away, holds its PID

cat >/dev/null # hook input is not needed

pid=$(cat "$AWAY_FLAG" 2>/dev/null || true)
[[ -n "$pid" ]] || exit 0

if ! ps -p "$pid" -o command= 2>/dev/null | grep -q "claude-away"; then
  rm -f "$AWAY_FLAG" # stale: claude-away was killed without cleaning up
  exit 0
fi

REASON='Away mode is on, so the question card is off. Follow "Question routing" in ~/.claude/CLAUDE.md: post each question to Slack now and check every 10 seconds (decisions: 10 min, then your recommendation; action approvals: 30 min, then pause).'

jq -n --arg reason "$REASON" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: $reason
  }
}'
