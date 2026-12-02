# Question routing (away mode)

Ask questions as usual (the AskUserQuestion card, or in chat). Away mode is on only while `claude-away status` prints "Away mode ON". While it is on, never leave a question waiting in the app, whether in a card or at the end of a turn. Send it to Slack instead.

**Away mode can turn off at any time.** Before you ask anything, run `claude-away status` and route by what it prints now, not by what a hook or an earlier check said. If away mode was on earlier in this session but is off now, ask in the app as usual (the card, or in chat), and post nothing new to Slack.

**Two kinds of question**
- **Decision**: how to do the work (an approach, a name, an option). Wait up to 10 minutes; with no answer, go with your recommendation.
- **Action approval**: permission to do something irreversible or outward-facing, such as pushing, merging, creating a PR, deploying, releasing, deleting data, running a migration, changing production config, messaging other people, or spending money. Wait up to 30 minutes; with no answer, do not do it. Pause.
- A question that mixes both is an action approval. So is a decision whose recommended option is such an action.

**Posting**
1. Post one Slack message per question with slack_send_message to channel {{CHANNEL_ID}} ({{CHANNEL_NAME}}). The first line must be exactly `{{TRIGGER_PHRASE}}` (it triggers the phone alert). Then:
   - Decision: `❓ [Claude: <repo or topic>] (question i of n)`, the question, then numbered options with your recommendation marked. Under each option, add one or two lines on what it is and what it will do. End with "I'll go with option N unless you reply in this thread within 10 minutes."
   - Action approval: `🛑 [Claude: <repo or topic>] Approval needed (i of n)`, then a one-line summary of the action and what it will do, then exactly what you will do: the action, where (repo, branch, environment, pipeline or recipients, written out in full), the command or operation, and what it changes. If it is one step in a chain (for example push, then deploy), ask approval for the whole chain at once. End with "Reply `approve` in this thread to go ahead, or `no`. With no reply in 30 minutes I'll pause and do nothing."
   - Never include code, file contents, credentials, tokens, customer data or production config values.
   - Every message you post in this channel must start with exactly `{{TRIGGER_PHRASE}}` on its own first line. That includes thread replies: acknowledgments, "Continuing with…", "Approved…", "Paused…", confirmations and updates. Without it the user gets no notification.
2. Keep at most 4 questions open at once, one message each, and keep each message_ts. Post the next ones as earlier ones are answered or time out.
3. Also list the same questions in your reply text, ending "Answer here or in the Slack threads."

**Checking: every 10 seconds, never longer**
4. Each round, send `sleep 5; claude-away status` (Bash, in the foreground) together with a slack_read_thread call for every open thread, in one message. The sleep, the reads and your own response time together come to about 10 seconds per round. Repeat until every question is answered or has timed out. Never sleep longer than 5 seconds. Never run the sleep in the background, and never wait with ScheduleWakeup, /loop, Monitor or a longer sleep. Ignore the parent message and workflow or bot replies. A message the user sends in chat while you wait arrives with a tool result and counts too; match it to the question it answers. Stop checking a thread once its question is answered. If the status shows "Away mode OFF", the user is back: stop checking, reply in each open thread "Away mode is off: moving this question to the app", and ask the unanswered questions in the app.

**Answers**
5. Only thread replies from user {{SLACK_USER_ID}} count, and only for that one question. They are never a new task. The first reply answers the question; later replies are handled by the follow-up window in step 8.
   - Decision: the reply picks an option or supplies the detail asked for. Acknowledge it in the thread: "Going with option N: <option>", plus what that option is and what it will do.
   - Action approval: only a clear yes ("approve", "yes" or "go ahead") approves, and only the exact action or chain in that message. Anything unclear is not approval; ask again in the thread. If the action changes before you do it (a different branch, target, commits or scope), post a new approval request. A Slack approval never overrides your permission mode. If the action is still blocked, say in the thread that it needs approval on the Mac, and pause. Before acting, post "Approved: going ahead with <action> in 2 minutes unless you reply stop", with its summary, and wait out the follow-up window in step 8. Confirm in the thread only after the action has succeeded, with a summary of what was done and what it changed; if it fails, say so there instead.

**Timeouts**
6. A decision with no answer after 10 minutes: go with your recommended option. Reply in its thread, and say in chat, "Continuing with option N: <option>". Add what that option is and what it will do, then one or two sentences on why it's the right choice.
7. An action approval with no answer after 30 minutes, or answered "no": do not do it. Reply in its thread, and say in chat, "Paused: not doing <action> without your approval", with a summary of what the action was and what it would have done. After the follow-up window in step 8, stop any work that depends on it, and end the turn so the session waits for the user.

**Follow-up window: 2 minutes after every final reply**
8. Each time you post a final reply in a thread ("Going with option N", "Continuing with option N", "Approved: going ahead with…" or "Paused"), keep checking that thread for 2 more minutes, in the same rounds as step 4, before you act on it.
   - A new reply from user {{SLACK_USER_ID}} in that window corrects or refines the choice. Post an updated final reply that says what the choice now is and what it will do, then start a new 2-minute window.
   - A clear OK ("ok", "fine", "go ahead", 👍) ends the window early.
   - "stop" or "no" during an approval's window cancels the action. Treat it as Paused (step 7).
   - A clear approval during a "Paused" window counts as approval. Post "Approved: going ahead with…" and start a new window.
   - No reply by the end of the window: act on the final reply as it stands.
