# claude-away

Answer Claude Code's questions from your phone while you're away from your laptop.

A Claude Code session stops whenever it needs you to make a decision or approve an action. If you've stepped away, it sits there until you come back. **claude-away** sends those questions to a private Slack channel instead. A Slack workflow pings your phone, you reply in the thread, and the session carries on.

If you don't reply in time, the session handles it safely:
- **Decisions** (which approach, which name, which option): it goes with its recommended option and posts what it chose and why.
- **Action approvals** (push, merge, deploy, delete, message people): it pauses and does nothing. Silence is never approval.

## How it works

```mermaid
sequenceDiagram
    participant You as You (phone)
    participant Slack as Private Slack channel
    participant WF as Slack workflow
    participant Claude as Claude Code session

    Claude->>Claude: Needs a decision; away mode is on
    Claude->>Slack: Posts the question (starts with your trigger phrase)
    Slack->>WF: Trigger phrase matched
    WF->>Slack: Replies in the thread with @you
    Slack-->>You: Push notification
    loop About every 10 seconds
        Claude->>Slack: Reads the thread
    end
    You->>Slack: Replies in the thread
    Claude->>Slack: "Going with option N", with what it does
    Note over Claude,Slack: Follow-up window: corrections still count
    Claude->>Claude: Carries on with the work
```

It has four parts:

1. **`claude-away` command.** You run it in a terminal before you leave. While it's running, away mode is on and your machine stays awake (`caffeinate` on macOS, PowerToys Awake or the Windows power API on Windows). Ctrl+C or closing the terminal turns it off.
2. **A question-card hook.** A `PreToolUse` hook on `AskUserQuestion`. While away mode is on, it blocks the in-app question card (which would otherwise wait forever) and tells the session to ask on Slack.
3. **An end-of-turn hook.** A `Stop` hook that catches questions left at the end of a turn, such as "Want me to push?", and sends them to Slack too.
4. **Routing instructions.** A section in your `CLAUDE.md` that tells every session how to post questions, how often to check for replies, what counts as an answer and what to do on a timeout.

Why a Slack workflow? Slack doesn't notify you about messages you post yourself, and the Slack connector posts as you. The workflow fires on a trigger phrase in each message and @mentions you, which does push to your phone.

### The rules each session follows

- **Every Slack message starts with your trigger phrase**, including thread replies, so every update notifies you.
- **Questions explain themselves.** Each option comes with what it is and what it will do. Approval requests spell out the exact action: repo, branch, environment and command.
- **Decisions** wait 10 minutes by default, then go with the recommendation.
- **Action approvals** wait 30 minutes by default, then pause. Only a clear "approve" counts, and only for the exact action asked about. If anything changes, the session asks again.
- **Follow-up window.** After every final reply ("Going with…", "Continuing with…", "Approved…", "Paused"), the session keeps watching the thread for 2 minutes before acting, so you can still correct it or say "stop".
- **Slack never overrides Claude Code's permission system.** If an approved action is still blocked by your permission mode, the session says so and pauses.
- **Messages carry summaries only**: never code, secrets, customer data or production config.

All the times are configurable during setup.

## Setup

You need:
- Claude Code (the desktop app or the CLI)
- a Slack MCP connector connected to Claude Code
- permission to create a private channel and a Workflow Builder workflow in your Slack workspace

Then:
1. Open a new Claude Code session on the machine you want to set up.
2. Paste in the prompt for your OS:
   - macOS: [`prompts/mac-setup-prompt.md`](prompts/mac-setup-prompt.md)
   - Windows: [`prompts/windows-setup-prompt.md`](prompts/windows-setup-prompt.md)
3. Answer Claude's questions. It recommends a value for everything: channel, timeouts, keep-awake settings and file locations. It walks you through creating the private Slack channel and the workflow, builds the scripts and hooks, merges them into your settings, and tests everything with you.

New sessions pick up away mode once setup is done.

## Using it

```bash
claude-away          # turn away mode on (stays in the foreground)
claude-away status   # check whether it's on, from another terminal
```

Press Ctrl+C or close the terminal to turn it off. Your laptop has to stay on and connected, so keep the lid open.

## License

[MIT](LICENSE)
