# Set up claude-away on this Windows PC

> **How to use this:** open Claude Code on your Windows PC (the desktop app or the terminal), start a new session, paste this whole page in and press Enter. Claude does the setup and asks you only for what it can't do itself. You don't need to know how to code.

## What I want

When I step away from this PC, I want my Claude Code sessions to keep working instead of waiting for me.

- I turn **away mode** on with one double-click or one command, and off by closing that window (or Ctrl+C). If I want, the command can also turn itself off after a set time, for example `claude-away -t 3600` for one hour.
- While away mode is on, every question a session needs me to answer goes to a private Slack channel, and my phone gets a notification.
- I answer in the question's Slack thread, or in the session chat if I'm back at the PC.
- There are two kinds of question:
  - **Decisions**, about how to do the work: with no answer within a timeout, the session goes with its recommended option and tells me what it chose and why.
  - **Action approvals**, for anything irreversible or outward-facing (push, merge, deploy, delete, message people): with no answer within a longer timeout, the session pauses and does nothing.
- After a session posts its final choice in a thread, it keeps watching that thread for a short follow-up window, so I can still correct it or say "stop".
- The PC stays awake while away mode is on.
- With away mode off, everything works exactly as before, including in sessions that were running while it was on: their questions come back to the app.

## How to run this setup (instructions for Claude)

Assume I may not be technical. Work through the phases below in order and follow these rules:

- **Do it yourself.** Run every command, create every file, look up every ID and run every test yourself. Ask me only for things you can't do: signing in to Slack, clicking inside Slack where your tools can't reach, approving an install or a Windows prompt, and approving changes.
- **Plain language.** No jargon. When you need me to do something, say exactly where to click and what I'll see, one small step at a time. Wait until I confirm each step before going on.
- **Explain briefly.** Before each phase, tell me in one or two sentences what you're about to do and why.
- **Ask few questions, with clear defaults.** Group questions into as few rounds as possible. Offer the recommended option first, marked "(Recommended)", and always let me type my own answer.
- **Don't assume.** Check this PC instead of guessing, and never use a value I haven't confirmed. Picking "recommended settings" counts as confirming the defaults below.
- **Be careful with my files.** Read a file before changing it, back it up first, and add to it instead of replacing it. This matters most for `%USERPROFILE%\.claude\settings.json` and `%USERPROFILE%\.claude\CLAUDE.md`. Write files as UTF-8 without a byte-order mark.
- **Ask before installing, deleting or changing system settings** (including my PATH). Say what will change and why.
- **Don't work around blocks.** If a permission check stops you from changing Claude Code's settings, don't look for a way around it. Ask me to approve it, or to switch the permission mode as described in Phase 0.
- **Keep going.** If something fails, explain it in plain words, fix what you can, and continue.
- **Run scripts the same way every time.** The scripts below are written for **Windows PowerShell 5.1**, which comes with Windows. Run them as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script>`, so my execution policy doesn't block them and works whether Claude Code runs hooks through Git Bash or PowerShell.

## Phase 0: Check what's already here (Claude does this)

1. **This PC.** Confirm it's Windows 10 or 11, and check:
   - that `powershell.exe` is available
   - whether `winget` is available
   - whether PowerToys is installed, and where `PowerToys.Awake.exe` is if so
   - whether Git Bash is installed
2. **Claude Code.** Note whether I'm in the desktop app or the terminal. It changes how the Slack connector is added and where settings are approved.
3. **Permission mode.** Find out which mode this session is in, and which is my default.
   - During setup, a mode that asks me to approve changes works best, so I can approve your edits to `settings.json` with a click.
   - If I'm in auto mode and it blocks a settings change, tell me exactly where to switch modes and what to pick.
4. **Slack connector.** Check whether a Slack MCP connector is connected, and list the tools it gives you. You need tools to:
   - send a message (with thread replies)
   - read a thread
   - read a channel

   These are helpful if present: search channels, search users, read a user profile and create a channel.

   Note each tool's full name as Claude Code shows it (for example `mcp__slack__slack_send_message`), and the send tool's parameter names for the channel and for the thread to reply in.
   - **If it's connected:** confirm it works by looking up my own Slack profile, and show me my name and Slack user ID.
   - **If it's missing:** set it up as far as you can, then hand over only the sign-in.
     - In the **desktop app or claude.ai**: Slack is added from the app's connector settings. Tell me the exact menu path and buttons, then I click **Connect** and sign in to Slack.
     - In the **terminal**: look up Slack's current official MCP server instructions, add it with `claude mcp add` yourself, then tell me to run `/mcp` and sign in.
     - Once I've signed in, check that the tools now work.
     - If my Slack workspace doesn't allow the connector, explain that plainly and stop. The next step is to ask a workspace admin.
5. **A folder for the command.** Check whether `%USERPROFILE%\.local\bin` is on my user PATH. If it isn't, ask before adding it. Change only my *user* PATH, never the system one. The Desktop shortcut in Phase 3 works either way.
6. **Report back** in a short list: what's ready, what you'll set up, and what you'll need from me.

## Phase 1: Choose settings

First ask one question: **"Use the recommended settings for everything? (Recommended)"**

**If I say yes**, use these values and ask only for anything still missing:

| Setting | Recommended value |
|---|---|
| Slack channel | A new private channel with only me in it, named `<my-first-name>-claude-questions`. Suggest the name and let me change it. |
| Trigger phrase | `claude question <random 9-digit number>`. Generate the number yourself. |
| Decision timeout | 10 minutes, then go with the recommendation |
| Approval timeout | 30 minutes, then pause and do nothing |
| Check interval | About every 10 seconds (a 5-second wait per round, because the reads and your response time add about 5 seconds) |
| Questions open at once | 4 |
| Follow-up window | 2 minutes after every final reply |
| Keep-awake | **PowerToys Awake**, installed from Microsoft with `winget install --id Microsoft.PowerToys -e` after I approve. It's tied to the away-mode process, so it stops when away mode stops. If winget isn't available or I decline, use the **built-in** option instead: the script asks Windows itself to stay awake, with nothing to install. Keep the display on either way. Closing the lid may still sleep the PC, depending on its power settings. |
| Command name | `claude-away` |
| Command folder | `%USERPROFILE%\.local\bin` |
| Away flag | `%USERPROFILE%\.claude\away` |
| Hook scripts | `%USERPROFILE%\.claude\hooks\away-question.ps1`, `%USERPROFILE%\.claude\hooks\away-stop.ps1` and `%USERPROFILE%\.claude\hooks\away-slack-guard.ps1` |
| Instructions file | `%USERPROFILE%\.claude\CLAUDE.md` |
| Default permission mode | `auto`, so sessions don't stop at permission prompts nobody can answer. Skip this if it's already the default. Explain the trade-off in one sentence, and let me say no. |
| Desktop shortcut | Yes: `Claude Away.cmd` on my Desktop (find the real Desktop folder with `[Environment]::GetFolderPath('Desktop')`, since it may be in OneDrive), which I double-click to turn away mode on |
| On timeout | Decisions go with the recommendation. Actions never happen on silence: they pause. |

**If I say no**, ask about each row above, in groups of up to 4 questions, with the recommended value first and a one-line explanation of each.

If PowerToys gets installed, run `PowerToys.Awake.exe --help` and use the arguments it actually lists: one ties it to a process ID, one keeps the display on. Don't guess them.

## Phase 2: Set up Slack (Claude does most of this)

1. **Channel.**
   - If your Slack tools can create channels, create the private channel yourself, with only me in it.
   - If they can't, walk me through it: in Slack, click **+** next to *Channels* → **Create a channel**, type the name, choose **Private**, click **Create**, and skip adding people.
   - Then find the channel ID yourself with your Slack tools, and confirm it's private.
2. **My user ID.** Look it up yourself; I only confirm it's me.
3. **Trigger phrase.** Generate it and show it to me; I'll paste it into the workflow.
4. **Workflow.** Your Slack tools usually can't create workflows, so walk me through it one step at a time. Wait for me after each step.
   1. In Slack, open the channel → click the channel name → **Workflows** (or **Tools → Workflow Builder**) → **New Workflow** → **Build Workflow**.
   2. **Start the workflow:** choose **"When a message is posted"** (it may be called *"…with keywords"*), pick the channel, and add one keyword group containing exactly the trigger phrase.
   3. **Add one step:** **"Reply to a message in thread"**.
      - Message to reply to: the message that started the workflow.
      - Reply text: type `@`, choose my name, then add ` Claude needs a decision.`
      - Leave **"Also send to conversation"** unticked.
   4. Click **Publish**. It won't run until it's published.

   Slack's menus change over time. If what I see doesn't match, ask me what's on screen and guide me from there.
5. **Check that notifications work.**
   1. Post a test message in the channel that starts with the trigger phrase.
   2. Within about 15 seconds, read its thread to see whether the workflow replied with my @mention.
   3. Ask whether my phone buzzed.
   4. If there's no workflow reply, check whether the workflow is published and the keyword matches exactly, and fix it with me.
   5. If the reply arrived but my phone didn't buzz, help me turn on Slack mobile notifications.

## Phase 3: Build the files (Claude does this)

Create the files below exactly as written, replacing every `{{PLACEHOLDER}}` with the chosen value from this table. Use full paths, not `%USERPROFILE%`.

| Placeholder | Value |
|---|---|
| `{{CHANNEL_ID}}`, `{{CHANNEL_NAME}}` | The Slack channel |
| `{{SLACK_USER_ID}}` | My Slack user ID |
| `{{TRIGGER_PHRASE}}` | The trigger phrase |
| `{{DECISION_MINUTES}}`, `{{APPROVAL_MINUTES}}`, `{{FOLLOWUP_MINUTES}}` | The timeouts |
| `{{SLEEP_SECONDS}}`, `{{MAX_OPEN}}` | The check interval wait and the open-question limit |
| `{{KEEP_AWAKE_METHOD}}` | `powertoys` or `builtin` |
| `{{AWAKE_EXE}}` | The full path to `PowerToys.Awake.exe`; empty for `builtin` |
| `{{AWAKE_ARGS}}` | The PowerToys Awake arguments from its `--help`, as a PowerShell array, tied to `$PID` with the display kept on. A typical value is `@('--use-pt-config','false','--display-on','true','--pid',"$PID")`. Use `@()` for `builtin`. |
| `{{DISPLAY_FLAG}}` | `0x2` to keep the display on, `0x0` to let it sleep (used by `builtin`) |
| `{{COMMAND_NAME}}`, `{{COMMAND_DIR}}` | The command's name and folder |
| `{{AWAY_FLAG}}`, `{{CARD_HOOK_PATH}}`, `{{STOP_HOOK_PATH}}`, `{{GUARD_HOOK_PATH}}` | The flag and hook paths |
| `{{INSTRUCTIONS_FILE}}` | The instructions file |
| `{{SEND_TOOL}}`, `{{READ_THREAD_TOOL}}`, `{{READ_CHANNEL_TOOL}}` | The Slack tool names you found in Phase 0 |
| `{{SEND_TOOL_MATCHER}}` | A hook matcher for the send tool's full name as Claude Code shows it, for example `mcp__slack__slack_send_message`. If more than one Slack connector is connected, use a pattern that covers all their send tools, such as `mcp__.*slack_send_message$`. |
| `{{CHANNEL_PARAM}}`, `{{THREAD_PARAM}}` | The send tool's parameter names for the channel and the thread to reply in (usually `channel_id` and `thread_ts`) |

If I changed the timeout behaviour, rewrite steps 6 and 7 of the routing section to match.

### 1. Away-mode command: `{{COMMAND_DIR}}\{{COMMAND_NAME}}.ps1`

```powershell
# Away mode for Claude Code sessions. While this runs in the foreground,
# questions go to Slack (see {{CARD_HOOK_PATH}} and {{STOP_HOOK_PATH}})
# and the PC is kept awake. Ctrl+C or closing the window turns it off.
#   {{COMMAND_NAME}} [on] [-t SECONDS]   start (stays in the foreground); with -t,
#                                        turn off by itself after SECONDS
#   {{COMMAND_NAME}} status
param(
  [string]$Mode = 'on',
  [Alias('t')][string]$Seconds = '' # optional: turn off by itself after this many seconds
)
$ErrorActionPreference = 'Stop'
$Usage = 'usage: {{COMMAND_NAME}} [on] [-t SECONDS] | {{COMMAND_NAME}} status'

$AwayFlag = '{{AWAY_FLAG}}'          # holds the PID of the running {{COMMAND_NAME}}
$KeepAwake = '{{KEEP_AWAKE_METHOD}}' # 'powertoys' or 'builtin'
$AwakeExe = '{{AWAKE_EXE}}'          # PowerToys.Awake.exe, used only for 'powertoys'

function Test-AwayProcess([string]$ProcId) {
  if ($ProcId -notmatch '^\d+$') { return $false }
  $p = Get-CimInstance Win32_Process -Filter "ProcessId=$ProcId" -ErrorAction SilentlyContinue
  return [bool]($p -and $p.CommandLine -match '{{COMMAND_NAME}}')
}

function Format-Duration([int]$s) { # seconds -> e.g. 1h 05m
  if ($s -ge 3600) { return '{0}h {1:00}m' -f [math]::Floor($s / 3600), [math]::Floor(($s % 3600) / 60) }
  if ($s -ge 60) { return '{0}m {1:00}s' -f [math]::Floor($s / 60), ($s % 60) }
  return "${s}s"
}

if ($Seconds -ne '' -and $Seconds -notmatch '^[1-9][0-9]*$') { [Console]::Error.WriteLine($Usage); exit 2 }

$running = if (Test-Path $AwayFlag) { (Get-Content $AwayFlag -Raw).Trim() } else { '' }

switch ($Mode) {
  'on' { }
  'status' {
    if (Test-AwayProcess $running) { "Away mode ON (pid $running)" } else { 'Away mode OFF' }
    exit 0
  }
  default { [Console]::Error.WriteLine($Usage); exit 2 }
}

if (Test-AwayProcess $running) {
  [Console]::Error.WriteLine("Away mode is already on in another window (pid $running).")
  exit 1
}

New-Item -ItemType Directory -Force -Path (Split-Path $AwayFlag) | Out-Null
[IO.File]::WriteAllText($AwayFlag, "$PID")
$awake = $null
try {
  if ($KeepAwake -eq 'powertoys') {
    # The process-ID argument ties Awake to this process, so it also ends if this script is killed outright.
    $awake = Start-Process -FilePath $AwakeExe -ArgumentList {{AWAKE_ARGS}} -WindowStyle Hidden -PassThru
  } else {
    Add-Type -Namespace Win32 -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);'
    # ES_CONTINUOUS | ES_SYSTEM_REQUIRED, plus ES_DISPLAY_REQUIRED when the display should stay on.
    # Windows releases this when the process ends.
    [Win32.Power]::SetThreadExecutionState(0x80000001 -bor {{DISPLAY_FLAG}}) | Out-Null
  }
  # With -t, the loop ends at the deadline and the finally block turns away mode off
  # completely. PowerToys Awake is tied to this process, so it stops too.
  $deadline = if ($Seconds) { (Get-Date).AddSeconds([int]$Seconds) } else { $null }
  Write-Host 'Away mode ON: questions go to Slack; the PC stays awake.'
  if ($deadline) {
    Write-Host ('It turns off by itself in {0} (until {1:HH:mm}).' -f (Format-Duration ([int]$Seconds)), $deadline)
  }
  Write-Host 'Close this window (or press Ctrl+C) to turn it off.'
  while (-not $deadline -or (Get-Date) -lt $deadline) { Start-Sleep -Seconds 1 }
  Write-Host ("Time's up after {0}." -f (Format-Duration ([int]$Seconds)))
} finally {
  # Remove the flag only if it is still ours.
  if ((Test-Path $AwayFlag) -and ((Get-Content $AwayFlag -Raw).Trim() -eq "$PID")) {
    Remove-Item $AwayFlag -Force
  }
  if ($awake -and -not $awake.HasExited) { Stop-Process -Id $awake.Id -Force -ErrorAction SilentlyContinue }
  if ($KeepAwake -ne 'powertoys') { [Win32.Power]::SetThreadExecutionState(0x80000000) | Out-Null }
  Write-Host ''
  Write-Host 'Away mode OFF: questions show in the app again; the PC can sleep.'
}
```

### 2. Launcher: `{{COMMAND_DIR}}\{{COMMAND_NAME}}.cmd`

This lets me type `{{COMMAND_NAME}}` in Command Prompt or PowerShell. After Ctrl+C, Command Prompt may ask "Terminate batch job (Y/N)?"; either answer is fine, because away mode is already off by then.

```bat
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0{{COMMAND_NAME}}.ps1" %*
```

### 3. Desktop shortcut (if chosen): `Claude Away.cmd` on my Desktop

Double-clicking it opens a window and turns away mode on. Closing that window turns it off.

```bat
@echo off
title Claude Away
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{{COMMAND_DIR}}\{{COMMAND_NAME}}.ps1"
```

### 4. Question-card hook: `{{CARD_HOOK_PATH}}`

```powershell
# PreToolUse hook for AskUserQuestion.
# While {{COMMAND_NAME}} is running, deny the question card (it blocks until
# answered in the app) and point the session at the Question routing section in
# {{INSTRUCTIONS_FILE}}: ask on Slack, which pushes to the user's phone.
# Otherwise let the card through.
$ErrorActionPreference = 'SilentlyContinue'
$null = [Console]::In.ReadToEnd() # hook input is not needed

$AwayFlag = '{{AWAY_FLAG}}' # written by {{COMMAND_NAME}}, holds its PID
if (-not (Test-Path $AwayFlag)) { exit 0 }

$procId = (Get-Content $AwayFlag -Raw).Trim()
$p = if ($procId -match '^\d+$') { Get-CimInstance Win32_Process -Filter "ProcessId=$procId" } else { $null }
if (-not ($p -and $p.CommandLine -match '{{COMMAND_NAME}}')) {
  Remove-Item $AwayFlag -Force # stale: {{COMMAND_NAME}} ended without cleaning up
  exit 0
}

$reason = 'Away mode is on, so the question card is off. Follow the Question routing section in {{INSTRUCTIONS_FILE}}: post each question to Slack now and check about every 10 seconds (decisions: {{DECISION_MINUTES}} min, then your recommendation; action approvals: {{APPROVAL_MINUTES}} min, then pause).'

@{
  hookSpecificOutput = @{
    hookEventName            = 'PreToolUse'
    permissionDecision       = 'deny'
    permissionDecisionReason = $reason
  }
} | ConvertTo-Json -Compress -Depth 5
```

### 5. End-of-turn hook: `{{STOP_HOOK_PATH}}`

```powershell
# Stop hook. While {{COMMAND_NAME}} is running, keep a session from ending its
# turn with a question or approval request left waiting in the app; it has to go
# to Slack instead (see the Question routing section in {{INSTRUCTIONS_FILE}}).
$ErrorActionPreference = 'SilentlyContinue'
$raw = [Console]::In.ReadToEnd()
$hookInput = try { $raw | ConvertFrom-Json } catch { $null }

# The session is already continuing because of this hook: let the turn end.
if ($hookInput -and $hookInput.stop_hook_active -eq $true) { exit 0 }

$AwayFlag = '{{AWAY_FLAG}}' # written by {{COMMAND_NAME}}, holds its PID
if (-not (Test-Path $AwayFlag)) { exit 0 }
$procId = (Get-Content $AwayFlag -Raw).Trim()
$p = if ($procId -match '^\d+$') { Get-CimInstance Win32_Process -Filter "ProcessId=$procId" } else { $null }
if (-not ($p -and $p.CommandLine -match '{{COMMAND_NAME}}')) { exit 0 }

$reason = 'Away mode is on. If this turn ends with a question or a request for approval, do not end it: post it to Slack and wait, per the Question routing section in {{INSTRUCTIONS_FILE}}. If you just paused after an unanswered approval, or nothing is waiting on the user, end the turn now.'

@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress
```

### 6. Slack guard hook: `{{GUARD_HOOK_PATH}}`

A session doesn't notice by itself when away mode turns off. This hook stops it from posting new questions to Slack once I'm back.

```powershell
# PreToolUse hook for the Slack send tool.
# While {{COMMAND_NAME}} is NOT running, block new questions to the away-mode
# channel, so a session that was in away mode earlier asks in the app again.
# Thread replies are let through, so open threads can still be closed out.
$ErrorActionPreference = 'SilentlyContinue'
$raw = [Console]::In.ReadToEnd()
$hookInput = try { $raw | ConvertFrom-Json } catch { $null }
$toolInput = if ($hookInput) { $hookInput.tool_input } else { $null }

# Only new top-level posts to the questions channel are checked.
if (-not $toolInput -or $toolInput.'{{CHANNEL_PARAM}}' -ne '{{CHANNEL_ID}}') { exit 0 }
if ($toolInput.'{{THREAD_PARAM}}') { exit 0 }

$AwayFlag = '{{AWAY_FLAG}}' # written by {{COMMAND_NAME}}, holds its PID
if (Test-Path $AwayFlag) {
  $procId = (Get-Content $AwayFlag -Raw).Trim()
  $p = if ($procId -match '^\d+$') { Get-CimInstance Win32_Process -Filter "ProcessId=$procId" } else { $null }
  if ($p -and $p.CommandLine -match '{{COMMAND_NAME}}') { exit 0 } # away mode is on: posting is the point
}

$reason = 'Away mode is off now: {{COMMAND_NAME}} is not running, so the user is back. Do not post questions to Slack. Ask in the app as usual (the AskUserQuestion card, or in chat). Replies in threads that are still open are allowed.'

@{
  hookSpecificOutput = @{
    hookEventName            = 'PreToolUse'
    permissionDecision       = 'deny'
    permissionDecisionReason = $reason
  }
} | ConvertTo-Json -Compress -Depth 5
```

### 7. Routing section: add to the end of `{{INSTRUCTIONS_FILE}}`

Create the file if it doesn't exist.

```markdown
# Question routing (away mode)

Ask questions as usual (the AskUserQuestion card, or in chat). Away mode is on only while `{{COMMAND_NAME}} status` prints "Away mode ON". While it is on, never leave a question waiting in the app, whether in a card or at the end of a turn. Send it to Slack instead.

**Away mode can turn off at any time.** Before you ask anything, run `{{COMMAND_NAME}} status` and route by what it prints now, not by what a hook or an earlier check said. If away mode was on earlier in this session but is off now, ask in the app as usual (the card, or in chat), and post nothing new to Slack.

**Two kinds of question**
- **Decision**: how to do the work (an approach, a name, an option). Wait up to {{DECISION_MINUTES}} minutes; with no answer, go with your recommendation.
- **Action approval**: permission to do something irreversible or outward-facing, such as pushing, merging, creating a PR, deploying, releasing, deleting data, running a migration, changing production config, messaging other people, or spending money. Wait up to {{APPROVAL_MINUTES}} minutes; with no answer, do not do it. Pause.
- A question that mixes both is an action approval. So is a decision whose recommended option is such an action.

**Posting**
1. Post one Slack message per question with {{SEND_TOOL}} to channel {{CHANNEL_ID}} ({{CHANNEL_NAME}}). The first line must be exactly `{{TRIGGER_PHRASE}}` (it triggers the phone alert). Then:
   - Decision: `❓ [Claude: <repo or topic>] (question i of n)`, the question, then numbered options with your recommendation marked. Under each option, add one or two lines on what it is and what it will do. End with "I'll go with option N unless you reply in this thread within {{DECISION_MINUTES}} minutes."
   - Action approval: `🛑 [Claude: <repo or topic>] Approval needed (i of n)`, then a one-line summary of the action and what it will do, then exactly what you will do: the action, where (repo, branch, environment, pipeline or recipients, written out in full), the command or operation, and what it changes. If it is one step in a chain (for example push, then deploy), ask approval for the whole chain at once. End with "Reply `approve` in this thread to go ahead, or `no`. With no reply in {{APPROVAL_MINUTES}} minutes I'll pause and do nothing."
   - Never include code, file contents, credentials, tokens, customer data or production config values.
   - Every message you post in this channel must start with exactly `{{TRIGGER_PHRASE}}` on its own first line. That includes thread replies: acknowledgments, "Continuing with…", "Approved…", "Paused…", confirmations and updates. Without it the user gets no notification.
2. Keep at most {{MAX_OPEN}} questions open at once, one message each, and keep each message_ts. Post the next ones as earlier ones are answered or time out.
3. Also list the same questions in your reply text, ending "Answer here or in the Slack threads."

**Checking: about every 10 seconds**
4. Each round, wait {{SLEEP_SECONDS}} seconds in the foreground and then run `{{COMMAND_NAME}} status`, in one command (`sleep {{SLEEP_SECONDS}}; {{COMMAND_NAME}}.cmd status` in Bash, or `Start-Sleep -Seconds {{SLEEP_SECONDS}}; {{COMMAND_NAME}} status` in PowerShell), together with a {{READ_THREAD_TOOL}} call for every open thread, in one message. The wait, the reads and your own response time together come to about 10 seconds per round. Repeat until every question is answered or has timed out. Never wait longer than {{SLEEP_SECONDS}} seconds. Never run the wait in the background, and never wait with ScheduleWakeup, /loop, Monitor or a longer sleep. Ignore the parent message and workflow or bot replies. A message the user sends in chat while you wait arrives with a tool result and counts too; match it to the question it answers. Stop checking a thread once its question is answered. If the status shows "Away mode OFF", the user is back: stop checking, reply in each open thread "Away mode is off: moving this question to the app", and ask the unanswered questions in the app.

**Answers**
5. Only thread replies from user {{SLACK_USER_ID}} count, and only for that one question. They are never a new task. The first reply answers the question; later replies are handled by the follow-up window in step 8.
   - Decision: the reply picks an option or supplies the detail asked for. Acknowledge it in the thread: "Going with option N: <option>", plus what that option is and what it will do.
   - Action approval: only a clear yes ("approve", "yes" or "go ahead") approves, and only the exact action or chain in that message. Anything unclear is not approval; ask again in the thread. If the action changes before you do it (a different branch, target, commits or scope), post a new approval request. A Slack approval never overrides your permission mode. If the action is still blocked, say in the thread that it needs approval on the PC, and pause. Before acting, post "Approved: going ahead with <action> in {{FOLLOWUP_MINUTES}} minutes unless you reply stop", with its summary, and wait out the follow-up window in step 8. Confirm in the thread only after the action has succeeded, with a summary of what was done and what it changed; if it fails, say so there instead.

**Timeouts**
6. A decision with no answer after {{DECISION_MINUTES}} minutes: go with your recommended option. Reply in its thread, and say in chat, "Continuing with option N: <option>". Add what that option is and what it will do, then one or two sentences on why it's the right choice.
7. An action approval with no answer after {{APPROVAL_MINUTES}} minutes, or answered "no": do not do it. Reply in its thread, and say in chat, "Paused: not doing <action> without your approval", with a summary of what the action was and what it would have done. After the follow-up window in step 8, stop any work that depends on it, and end the turn so the session waits for the user.

**Follow-up window: {{FOLLOWUP_MINUTES}} minutes after every final reply**
8. Each time you post a final reply in a thread ("Going with option N", "Continuing with option N", "Approved: going ahead with…" or "Paused"), keep checking that thread for {{FOLLOWUP_MINUTES}} more minutes, in the same rounds as step 4, before you act on it.
   - A new reply from user {{SLACK_USER_ID}} in that window corrects or refines the choice. Post an updated final reply that says what the choice now is and what it will do, then start a new {{FOLLOWUP_MINUTES}}-minute window.
   - A clear OK ("ok", "fine", "go ahead", 👍) ends the window early.
   - "stop" or "no" during an approval's window cancels the action. Treat it as Paused (step 7).
   - A clear approval during a "Paused" window counts as approval. Post "Approved: going ahead with…" and start a new window.
   - No reply by the end of the window: act on the final reply as it stands.
```

## Phase 4: Register the hooks (Claude does this; I approve)

Add these entries to `%USERPROFILE%\.claude\settings.json` with your file-editing tools. If the file doesn't exist, create it.
- Back it up first, read it, and add to the existing `hooks` arrays and `autoMode.allow` list instead of replacing them.
- If `autoMode.allow` doesn't exist yet, start it with `"$defaults"` so the built-in rules still apply.
- Leave out `permissions.defaultMode` if it's already `auto` or I said no.
- In JSON, write each backslash in a path as `\\`.
- Don't set `askUserQuestionTimeout`; the desktop app ignores it.
- Afterwards, re-read the file and confirm it's still valid JSON.

```json
{
  "permissions": { "defaultMode": "auto" },
  "hooks": {
    "PreToolUse": [
      { "matcher": "AskUserQuestion", "hooks": [ { "type": "command", "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"{{CARD_HOOK_PATH}}\"", "timeout": 5 } ] },
      { "matcher": "{{SEND_TOOL_MATCHER}}", "hooks": [ { "type": "command", "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"{{GUARD_HOOK_PATH}}\"", "timeout": 5 } ] }
    ],
    "Stop": [
      { "hooks": [ { "type": "command", "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"{{STOP_HOOK_PATH}}\"", "timeout": 5 } ] }
    ]
  },
  "autoMode": {
    "allow": [
      "$defaults",
      "Posting to and reading the user's private Slack channel {{CHANNEL_NAME}} ({{CHANNEL_ID}}) with the Slack MCP tools {{SEND_TOOL}}, {{READ_THREAD_TOOL}} and {{READ_CHANNEL_TOOL}}, to ask the user a question while away mode ({{COMMAND_NAME}}) is on"
    ]
  }
}
```

If the edit is blocked, don't work around it. Ask me to approve it, or tell me how to switch to a permission mode that lets me approve it.

## Phase 5: Test everything (Claude does this; I help with my phone)

Tell me the result of each test in plain words. These scripts are new on Windows, so treat this as their first real run. Fix and re-test anything that fails.

1. **Hooks.** Pipe input into each hook with `'{}' | powershell.exe -NoProfile -ExecutionPolicy Bypass -File <hook>`.
   - With away mode off, both print nothing.
   - With away mode on, the question-card hook prints a "deny".
   - With away mode on, the end-of-turn hook prints `"block"` for `{"stop_hook_active":false}`, and nothing for `{"stop_hook_active":true}`.
   - Pipe a send-tool input into the Slack guard hook, for example `{"tool_input":{"{{CHANNEL_PARAM}}":"{{CHANNEL_ID}}","message":"test"}}`. With away mode off, it prints a "deny". With away mode on, it prints nothing. It prints nothing for a thread reply (add `"{{THREAD_PARAM}}":"1234567890.123456"`) or for another channel, whether away mode is on or off.
2. **Starting and hard-stopping.**
   1. Start the command in a new window with `Start-Process powershell.exe -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','<path to .ps1>'`.
   2. Check that the flag holds its PID, that `{{COMMAND_NAME}} status` says ON, and, for PowerToys, that `PowerToys.Awake` is running.
   3. Stop it with `Stop-Process -Id <pid> -Force`.
   4. Check that the question-card hook removes the leftover flag and lets questions through, and that `PowerToys.Awake` (if used) has exited.
3. **Timer.** Start the command in a new window with `-t 5` added to its arguments.
   - While it runs, `status` should say ON.
   - About 7 seconds later, check that it exited by itself, removed the away flag and, for PowerToys, that `PowerToys.Awake` has exited.
   - Check that bad values (`-t 0`, `-t abc`) are rejected with the usage message and exit code 2.
   - Check that without `-t`, it keeps running until stopped.
4. **Live test with me.** Ask me to double-click **Claude Away** on the Desktop to turn away mode on. Then:
   1. Ask one decision and one action approval in a single question card, and confirm the hook blocks it.
   2. Post both to Slack. I tell you whether my phone buzzed and answer both. Check that you read my replies within about 10–15 seconds, and that you do only the approved action. Use a harmless one, such as creating an empty file in a temporary folder.
   3. After you acknowledge the decision, I post a correction in its thread during the follow-up window. Check that you post an updated reply and act only on the corrected choice. Use a 1-minute window for this test.
   4. Post one more decision and one more approval, and let both time out. Use 2 minutes for the test and say so in the messages. Check that the decision posts "Continuing with option N…" with a summary, and that the approval posts "Paused…" and does nothing.
   5. End your turn while away mode is on, and check that the end-of-turn hook stops you once.
   6. Ask me to press Ctrl+C in the Claude Away window, check that away mode is off, then ask me to start it again and close the window, and check again. A closed window may leave the flag behind; the hooks should then treat it as stale.
   7. In this same session, ask me one more test question. Check that it shows in the app, not on Slack.
5. Delete any test files you created, after asking me.

## Phase 6: Hand-off

Finish with a short, friendly summary in plain words:
- **Daily use:** before leaving, double-click **Claude Away** on the Desktop (or run `{{COMMAND_NAME}}`). Keep the PC plugged in and awake. To stop, close that window. For a fixed time, run `{{COMMAND_NAME}} -t SECONDS` (for example `{{COMMAND_NAME}} -t 3600` for one hour); it turns everything off by itself when the time is up. Only sessions started after setup use away mode.
- **Answering:** reply in the question's Slack thread. Use `approve` or `no` for approvals, or the option number or a few words for decisions.
- **Troubleshooting:**
  - No phone alert: check Slack notifications are on, and that the workflow is published.
  - Questions don't go to Slack: check away mode is on with `{{COMMAND_NAME}} status`, and that the session was started after setup.
  - Questions still go to Slack after I turned away mode off: check it's really off with `{{COMMAND_NAME}} status`. The Slack guard hook only stops new posts to the channel; replies in threads that were already open still go through.
- **Undo:** to remove everything, delete the command files, the Desktop shortcut and the three hooks; remove the hook entries and the allow rule from `settings.json`; remove the Question routing section from `{{INSTRUCTIONS_FILE}}`; uninstall PowerToys if it was installed only for this; and delete the Slack workflow and channel if I want. Offer to do all of this for me.

## Facts about Claude Code and Slack (design around these)

- **Cards block.** The desktop app's question card (AskUserQuestion) waits until it's answered, and the desktop app ignores `askUserQuestionTimeout`. So in away mode the card has to be blocked and the question sent to Slack instead.
- **End-of-turn questions skip the card.** Sessions often ask at the end of a turn instead, especially for approvals ("Want me to push?"). The Stop hook catches those.
- **Sessions don't notice away mode turning off.** Hooks only speak up while away mode is on, so a session that saw one earlier keeps posting to Slack after I'm back, without trying the card. That's why the routing rules re-check `{{COMMAND_NAME}} status` before every question and in every check round, and why the Slack guard hook blocks new posts while away mode is off.
- **My own posts don't notify me.** Slack doesn't push notifications for messages I post myself, and the Slack connector posts as me. A workflow reply that @mentions me does push.
- **The workflow fires on connector posts and on thread replies.** Messages posted through the Slack connector (shown as "Sent using Claude") trigger a keyword workflow, but only once it's published. Thread replies trigger it too, which is why every message must start with the trigger phrase.
- **Chat answers reach a waiting session.** A message I type in chat while a session is working reaches it mid-turn with its next tool result.
- **Tool calls run one after another.** Calls sent in one message don't run at the same time, so each check round takes the wait plus the reads plus your response time.
- **Closing a window may skip cleanup.** Windows gives a closing console window only a few seconds, so the script's cleanup may not run. The hooks check that the away-mode process is really alive, and clean up a stale flag themselves.
- **Remote Control may be off.** Some organizations disable it; this setup doesn't need it.
