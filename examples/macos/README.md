# macOS reference setup

These are the files from a working claude-away setup on macOS, with every personal value replaced by a `{{PLACEHOLDER}}`. The [macOS setup prompt](../../prompts/mac-setup-prompt.md) builds the same files for you (the wording of a few messages differs slightly). They need nothing beyond what ships with macOS.

**You don't need these to get started.** Paste the setup prompt into Claude Code and it does everything for you: it checks your setup, connects Slack, creates the channel, writes these files, adds a Desktop shortcut and tests it all. Use these files if you'd rather see the finished result, or install it by hand.

| File | Install to | What it does |
|---|---|---|
| [`bin/claude-away`](bin/claude-away) | a folder on your `PATH`, e.g. `~/.local/bin/` | The away-mode command. Writes its PID to `~/.claude/away`, keeps the Mac awake with `caffeinate -dis`, and cleans up on Ctrl+C or tab close. Optional `-t SECONDS` (e.g. `claude-away -t 3600`) passes the same `-t` to `caffeinate` and turns away mode off by itself when the time is up. |
| [`hooks/away-question.sh`](hooks/away-question.sh) | `~/.claude/hooks/` | `PreToolUse` hook on `AskUserQuestion`. While away mode is on, it blocks the question card and points the session at the routing rules. It also removes a stale flag. |
| [`hooks/away-stop.sh`](hooks/away-stop.sh) | `~/.claude/hooks/` | `Stop` hook. While away mode is on, it stops a session from ending its turn with a question still waiting. |
| [`hooks/away-slack-guard.sh`](hooks/away-slack-guard.sh) | `~/.claude/hooks/` | `PreToolUse` hook on the Slack send tool. While away mode is off, it blocks new questions to your channel, so a session that was in away mode earlier asks in the app again. Thread replies still go through. |
| [`claude-md-section.md`](claude-md-section.md) | append to `~/.claude/CLAUDE.md` | The routing rules every session follows: how to post, check, decide and time out. |
| [`settings-snippet.json`](settings-snippet.json) | merge into `~/.claude/settings.json` | Registers the three hooks, makes auto mode the default and lets sessions use the Slack channel without a permission prompt. |

## Placeholders

| Placeholder | Replace with |
|---|---|
| `{{CHANNEL_ID}}` | Your private Slack channel's ID (starts with `C`) |
| `{{CHANNEL_NAME}}` | Its name, e.g. `#yourname-claude-questions` |
| `{{SLACK_USER_ID}}` | Your Slack user ID (starts with `U`) |
| `{{TRIGGER_PHRASE}}` | The phrase your Slack workflow matches, e.g. `claude question 123456789` |

The timeouts in the files are the defaults: decisions 10 minutes, action approvals 30 minutes, checks about every 10 seconds (`sleep 5` per round), at most 4 open questions and a 2-minute follow-up window. If you change any of them, change them in every file that mentions them: `claude-md-section.md` and the hook messages.

## By hand

1. Create the private Slack channel and the keyword workflow, as described in the macOS setup prompt.
2. Copy the files to the locations above, replace the placeholders and run `chmod +x` on the scripts.
3. Merge `settings-snippet.json` into `~/.claude/settings.json`. Don't replace the file: add to the existing `hooks` arrays and `autoMode.allow`, and keep it valid JSON.
4. Start a new Claude Code session, run `claude-away` in a terminal, and ask the session to ask you something. Then stop `claude-away` and ask again: the question should come back to the app.

The guard hook's matcher, `mcp__.*slack_send_message$`, covers the usual Slack connector's send tool. If yours is named differently, change the matcher to match it, and check that the tool's parameters are called `channel_id` and `thread_ts`, as the hook expects.

> The Windows version lives only in the [Windows setup prompt](../../prompts/windows-setup-prompt.md) for now. It hasn't been run on a real Windows machine yet.
