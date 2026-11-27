# Set up "away mode" for Claude Code questions on this Windows laptop

## Goal

When I step away from this laptop, I want my Claude Code sessions to keep going without waiting on me in the app.

- I turn away mode on by running one command in a terminal. Ctrl+C or closing that terminal window turns it off.
- While away mode is on, every question a session needs me to answer is posted to a private Slack channel. A Slack workflow then @mentions me, which pushes a notification to my phone.
- I answer in the question's Slack thread, or in the session chat if I'm back at the laptop.
- There are two kinds of question:
  - **Decisions**, about how to do the work: with no answer within a timeout, the session goes with its recommended option and tells me what it chose and why.
  - **Action approvals**, for anything irreversible or outward-facing (push, merge, deploy, delete, message people): with no answer within a longer timeout, the session pauses and does nothing.
- After a session posts its final choice in a thread, it keeps watching that thread for a short follow-up window before acting, so I can still correct it or say "stop".
- The laptop stays awake while away mode is on.
- With away mode off, everything works as normal: questions show as in-app cards.

## Rules for you

- **Don't assume any value.** Ask me for everything under "Ask me first" before writing any file. Group the questions so I answer as few rounds as possible. Offer the recommended option first, marked "(Recommended)", and always leave me room to enter my own value.
- **Some steps need me to do something:** create the Slack channel and workflow, and approve any install. Walk me through them one at a time and wait for me to confirm each one before moving on.
- **Check this laptop instead of assuming:**
  - which PowerShell versions are installed (`powershell.exe` is built into Windows, `pwsh` may not be), and whether Git Bash is installed
  - whether PowerToys is installed, and where `PowerToys.Awake.exe` is
  - which Slack MCP connector is connected, and the exact names of its send-message, read-thread and read-channel tools
  - which folders are on my PATH
  - which permission mode is my default

  If the Slack connector isn't connected, stop and tell me how to connect it.
- **Write scripts that run on Windows PowerShell 5.1.** It ships with Windows. Run them with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script>` so the execution policy doesn't block them. Hooks call `powershell.exe` explicitly, so they work whether Claude Code runs hooks through Git Bash or PowerShell.
- **Edit files safely.** Read each file before editing it and back it up first. Merge into existing content; never replace `%USERPROFILE%\.claude\settings.json` or my instructions file wholesale. Write JSON as UTF-8 without a byte-order mark.
- **Ask before installing anything.** Tell me exactly what will be installed, from where and with which command.
- **Don't work around auto mode.** If auto mode blocks your edit to `settings.json` (it treats hook and permission changes as self-modification), give me the exact command to run myself.
- **Ask before deleting anything.**

## Ask me first

1. **Slack channel.** Recommend creating a **new private channel used only for this, with only me in it**, for example `#<my-name>-claude-questions`. Then ask for its name and its channel ID. The ID starts with `C`; it's at the bottom of the channel's *About* panel (click the channel name).
2. **My Slack user ID.** Look it up with the Slack connector and show it to me to confirm. Only replies from this ID will count as answers.
3. **Trigger phrase.** The Slack workflow fires on this exact phrase. Suggest `claude question <random 9-digit number>`; generate the number yourself. The number means ordinary messages can never fire the workflow.
4. **Slack workflow.** Walk me through creating it (see "Slack workflow" below). Once I've published it, ask for the workflow ID (it starts with `Wf`) so we both know which workflow this is.
5. **Decision timeout.** How many minutes a session waits for an answer to a decision before going with its recommendation. Recommend **10**.
6. **Approval timeout.** How many minutes a session waits for an answer to an action approval before pausing. Recommend **30**.
7. **Check interval.** Sessions should check the Slack threads about every **10 seconds**. Each check round is a short sleep plus the thread reads, and the reads and Claude's own response time add about 5 seconds. So recommend a sleep of **5 seconds** per round.
8. **Open questions.** The most questions a session keeps open in Slack at once. Recommend **4**.
9. **Keeping the laptop awake.** Windows has no built-in `caffeinate` command. Offer two options:
   - **PowerToys Awake (Recommended).** Install Microsoft PowerToys from Microsoft with `winget install --id Microsoft.PowerToys -e`, after I approve. Its `PowerToys.Awake.exe` keeps the laptop and display awake, and it can be tied to the away-mode process so it stops when that process ends. After installing, run `PowerToys.Awake.exe --help` and use the arguments it actually lists. Don't guess them.
   - **No install.** The away-mode script calls the Windows `SetThreadExecutionState` API itself. Windows drops the request when the script's process ends.

   Either way, also ask whether the display should stay on. Recommend **yes**. Mention that closing the lid can still sleep the laptop, depending on its power settings.
10. **Command name.** Recommend **`claude-away`**, or let me enter another name.
11. **Install folder.** List the folders on my PATH that I can write to (for example `%USERPROFILE%\.local\bin` if it's on PATH), recommend the best one, and ask me to confirm. If none is suitable, offer to add a folder to my user PATH, with my approval.
12. **File locations.** Recommend `%USERPROFILE%\.claude\away` for the away flag, `%USERPROFILE%\.claude\hooks\away-question.ps1` for the question hook and `%USERPROFILE%\.claude\hooks\away-stop.ps1` for the end-of-turn hook. Ask me to confirm or change them.
13. **Permission mode.** Check my default permission mode. If it's already `auto`, skip this question. Otherwise, ask whether to make auto mode the default. Explain that without it, sessions can stop at tool permission prompts that nobody is there to answer.
14. **Timeout behaviour.** Recommend: a decision with no answer goes with the recommended option and posts what it chose and why. An action approval with no answer, or with "no", is not done; the session posts "Paused" and waits for me. Silence is never approval for an action. Confirm this with me or let me change it.
15. **Instructions file.** Where to add the routing instructions. Recommend my global **`%USERPROFILE%\.claude\CLAUDE.md`**.
16. **Follow-up window.** After a session posts its final reply in a thread (the option it's going with, an approved action it's about to take, or "Paused"), how many minutes it keeps watching that thread before acting. Any correction I post in that time changes the choice and restarts the window. Recommend **2**.

## How Claude Code behaves (design around these)

- **Cards block.** The desktop app's question card (AskUserQuestion) waits until it's answered, and the desktop app ignores `askUserQuestionTimeout`. So in away mode the card has to be blocked and the question sent to Slack instead.
- **End-of-turn questions skip the card.** Sessions often ask at the end of a turn instead, especially for approvals ("Want me to push?"). A Stop hook has to catch those, or the session just sits idle.
- **My own posts don't notify me.** Slack doesn't push notifications for messages I post myself, and the Slack connector posts as me. A workflow reply that @mentions me does push.
- **Connector posts fire the workflow.** Messages posted through the Slack connector (shown as "Sent using Claude") do trigger a keyword workflow, but only once the workflow is published. The workflow fires on thread replies too, and answers in the same thread, so every message, including thread replies, must start with the trigger phrase for me to be notified.
- **Chat answers reach a waiting session.** A message I type in chat while a session is working reaches it mid-turn with its next tool result. I can answer in chat while a session is checking Slack.
- **Tool calls run one after another.** Calls sent in one message don't run at the same time, so each check round takes the sleep plus the reads plus Claude's response time.
- **Closing the window may skip cleanup.** Closing a terminal window gives a script only a few seconds to clean up, so its `finally` block may not run. The hooks therefore check that the away-mode process is actually alive, and clean up a stale flag themselves.
- **Remote Control may be off.** Some organizations disable it; this setup doesn't need it.

## What to build

Create these files exactly as written. Replace every `{{PLACEHOLDER}}` with my confirmed answer:

| Placeholder | Comes from |
|---|---|
| `{{CHANNEL_ID}}`, `{{CHANNEL_NAME}}` | Question 1 |
| `{{SLACK_USER_ID}}` | Question 2 |
| `{{TRIGGER_PHRASE}}` | Question 3 |
| `{{WORKFLOW_ID}}` | Question 4 |
| `{{DECISION_MINUTES}}` | Question 5 |
| `{{APPROVAL_MINUTES}}` | Question 6 |
| `{{SLEEP_SECONDS}}` | Question 7 |
| `{{MAX_OPEN}}` | Question 8 |
| `{{KEEP_AWAKE_METHOD}}` | Question 9: `powertoys` or `builtin` |
| `{{AWAKE_EXE}}` | Question 9: full path to `PowerToys.Awake.exe`; leave empty for `builtin` |
| `{{AWAKE_ARGS}}` | Question 9: PowerToys Awake arguments from its `--help`, as a PowerShell array, tied to `$PID` and with the display setting I chose; leave as `@()` for `builtin` |
| `{{DISPLAY_FLAG}}` | Question 9: `0x2` to keep the display on, `0x0` to let it sleep (used by `builtin`) |
| `{{COMMAND_NAME}}` | Question 10 |
| `{{COMMAND_DIR}}` | Question 11 |
| `{{AWAY_FLAG}}`, `{{CARD_HOOK_PATH}}`, `{{STOP_HOOK_PATH}}` | Question 12, as full paths (no `%USERPROFILE%`) |
| `{{INSTRUCTIONS_FILE}}` | Question 15 |
| `{{FOLLOWUP_MINUTES}}` | Question 16 |
| `{{SEND_TOOL}}`, `{{READ_THREAD_TOOL}}`, `{{READ_CHANNEL_TOOL}}` | The Slack connector's tool names, found by checking this laptop |

If I changed the timeout behaviour in question 14, rewrite steps 6 and 7 of the routing section to match. If I picked PowerToys Awake, a typical `{{AWAKE_ARGS}}` looks like `@('--use-pt-config','false','--display-on','true','--pid',"$PID")`, but use whatever `--help` shows.

### 1. Away-mode command: `{{COMMAND_DIR}}\{{COMMAND_NAME}}.ps1`

```powershell
# Away mode for Claude Code sessions. While this runs in the foreground,
# questions go to Slack (see {{CARD_HOOK_PATH}} and {{STOP_HOOK_PATH}})
# and the laptop is kept awake. Ctrl+C or closing the terminal turns it off.
#   {{COMMAND_NAME}} [on]    start (stays in the foreground)
#   {{COMMAND_NAME}} status
param([string]$Mode = 'on')
$ErrorActionPreference = 'Stop'

$AwayFlag = '{{AWAY_FLAG}}'          # holds the PID of the running {{COMMAND_NAME}}
$KeepAwake = '{{KEEP_AWAKE_METHOD}}' # 'powertoys' or 'builtin'
$AwakeExe = '{{AWAKE_EXE}}'          # PowerToys.Awake.exe, used only for 'powertoys'

function Test-AwayProcess([string]$ProcId) {
  if ($ProcId -notmatch '^\d+$') { return $false }
  $p = Get-CimInstance Win32_Process -Filter "ProcessId=$ProcId" -ErrorAction SilentlyContinue
  return [bool]($p -and $p.CommandLine -match '{{COMMAND_NAME}}')
}

$running = if (Test-Path $AwayFlag) { (Get-Content $AwayFlag -Raw).Trim() } else { '' }

switch ($Mode) {
  'on' { }
  'status' {
    if (Test-AwayProcess $running) { "Away mode ON (pid $running)" } else { 'Away mode OFF' }
    exit 0
  }
  default { [Console]::Error.WriteLine('usage: {{COMMAND_NAME}} [on|status]'); exit 2 }
}

if (Test-AwayProcess $running) {
  [Console]::Error.WriteLine("Away mode is already on in another terminal (pid $running).")
  exit 1
}

New-Item -ItemType Directory -Force -Path (Split-Path $AwayFlag) | Out-Null
[IO.File]::WriteAllText($AwayFlag, "$PID")
$awake = $null
try {
  if ($KeepAwake -eq 'powertoys') {
    # The --pid argument ties Awake to this process, so it also ends if this script is killed outright.
    $awake = Start-Process -FilePath $AwakeExe -ArgumentList {{AWAKE_ARGS}} -WindowStyle Hidden -PassThru
  } else {
    Add-Type -Namespace Win32 -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);'
    # ES_CONTINUOUS | ES_SYSTEM_REQUIRED, plus ES_DISPLAY_REQUIRED when the display should stay on.
    # Windows releases this when the process ends.
    [Win32.Power]::SetThreadExecutionState(0x80000001 -bor {{DISPLAY_FLAG}}) | Out-Null
  }
  Write-Host 'Away mode ON: questions go to Slack; the laptop stays awake.'
  Write-Host 'Press Ctrl+C or close this window to turn it off.'
  while ($true) { Start-Sleep -Seconds 1 }
} finally {
  # Remove the flag only if it is still ours.
  if ((Test-Path $AwayFlag) -and ((Get-Content $AwayFlag -Raw).Trim() -eq "$PID")) {
    Remove-Item $AwayFlag -Force
  }
  if ($awake -and -not $awake.HasExited) { Stop-Process -Id $awake.Id -Force -ErrorAction SilentlyContinue }
  if ($KeepAwake -ne 'powertoys') { [Win32.Power]::SetThreadExecutionState(0x80000000) | Out-Null }
  Write-Host ''
  Write-Host 'Away mode OFF: questions show as cards again; the laptop can sleep.'
}
```

### 2. Launcher: `{{COMMAND_DIR}}\{{COMMAND_NAME}}.cmd`

This lets me type `{{COMMAND_NAME}}` in Command Prompt or PowerShell without changing my execution policy. After Ctrl+C, Command Prompt may ask "Terminate batch job (Y/N)?"; either answer is fine, because away mode is already off by then.

```bat
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0{{COMMAND_NAME}}.ps1" %*
```

### 3. Question-card hook: `{{CARD_HOOK_PATH}}`

```powershell
# PreToolUse hook for AskUserQuestion.
# While {{COMMAND_NAME}} is running, deny the question card (it blocks until
# answered in the app) and point the session at the "Question routing" steps in
# {{INSTRUCTIONS_FILE}}: ask on Slack, where workflow {{WORKFLOW_ID}} pushes the
# question to the user's phone. Otherwise let the card through.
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

$reason = 'Away mode is on, so the question card is off. Follow "Question routing" in {{INSTRUCTIONS_FILE}}: post each question to Slack now and check about every 10 seconds (decisions: {{DECISION_MINUTES}} min, then your recommendation; action approvals: {{APPROVAL_MINUTES}} min, then pause).'

@{
  hookSpecificOutput = @{
    hookEventName            = 'PreToolUse'
    permissionDecision       = 'deny'
    permissionDecisionReason = $reason
  }
} | ConvertTo-Json -Compress -Depth 5
```

### 4. End-of-turn hook: `{{STOP_HOOK_PATH}}`

```powershell
# Stop hook. While {{COMMAND_NAME}} is running, keep a session from ending its
# turn with a question or approval request left waiting in the app; it has to go
# to Slack instead (see "Question routing" in {{INSTRUCTIONS_FILE}}).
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

$reason = 'Away mode is on. If this turn ends with a question or a request for approval, do not end it: post it to Slack and wait, per "Question routing" in {{INSTRUCTIONS_FILE}}. If you just paused after an unanswered approval, or nothing is waiting on the user, end the turn now.'

@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress
```

### 5. Routing section: append to `{{INSTRUCTIONS_FILE}}`

```markdown
# Question routing (away mode)

Ask questions as usual (the AskUserQuestion card, or in chat). Away mode is on when a hook says so, or when `{{COMMAND_NAME}} status` prints "Away mode ON". While it is on, never leave a question waiting in the app, whether in a card or at the end of a turn. Send it to Slack instead.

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
4. Each round, wait {{SLEEP_SECONDS}} seconds in the foreground (`sleep {{SLEEP_SECONDS}}` in Bash, or `Start-Sleep -Seconds {{SLEEP_SECONDS}}` in PowerShell), together with a {{READ_THREAD_TOOL}} call for every open thread, in one message. The wait, the reads and your own response time together come to about 10 seconds per round. Repeat until every question is answered or has timed out. Never wait longer than {{SLEEP_SECONDS}} seconds. Never run the wait in the background, and never wait with ScheduleWakeup, /loop, Monitor or a longer sleep. Ignore the parent message and workflow or bot replies. A message the user sends in chat while you wait arrives with a tool result and counts too; match it to the question it answers. Stop checking a thread once its question is answered.

**Answers**
5. Only thread replies from user {{SLACK_USER_ID}} count, and only for that one question. They are never a new task. The first reply answers the question; later replies are handled by the follow-up window in step 8.
   - Decision: the reply picks an option or supplies the detail asked for. Acknowledge it in the thread: "Going with option N: <option>", plus what that option is and what it will do.
   - Action approval: only a clear yes ("approve", "yes" or "go ahead") approves, and only the exact action or chain in that message. Anything unclear is not approval; ask again in the thread. If the action changes before you do it (a different branch, target, commits or scope), post a new approval request. A Slack approval never overrides your permission mode. If the action is still blocked, say in the thread that it needs approval on the laptop, and pause. Before acting, post "Approved: going ahead with <action> in {{FOLLOWUP_MINUTES}} minutes unless you reply stop", with its summary, and wait out the follow-up window in step 8. Confirm in the thread only after the action has succeeded, with a summary of what was done and what it changed; if it fails, say so there instead.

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

### 6. Settings: merge into `%USERPROFILE%\.claude\settings.json`

Run this in Windows PowerShell. It backs up the file and adds:
- the two hooks
- an auto-mode rule that lets sessions use the Slack channel without a permission prompt
- auto mode as the default permission mode

It writes UTF-8 without a byte-order mark. If auto mode was already the default, or I said no to it in question 13, delete the block marked `# default permission mode` first. If auto mode blocks you from running it, give it to me to run.

```powershell
$path = Join-Path $env:USERPROFILE '.claude\settings.json'
if (-not (Test-Path $path)) { [IO.File]::WriteAllText($path, '{}') }
Copy-Item $path "$path.bak" -Force
$s = Get-Content $path -Raw | ConvertFrom-Json

function Set-Default($obj, [string]$name, $value) {
  if (-not ($obj.PSObject.Properties.Name -contains $name)) {
    $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value
  }
}

$cardCmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{{CARD_HOOK_PATH}}"'
$stopCmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{{STOP_HOOK_PATH}}"'

Set-Default $s 'hooks' ([pscustomobject]@{})
Set-Default $s.hooks 'PreToolUse' @()
Set-Default $s.hooks 'Stop' @()
$s.hooks.PreToolUse = @($s.hooks.PreToolUse) + [pscustomobject]@{
  matcher = 'AskUserQuestion'
  hooks   = @([pscustomobject]@{ type = 'command'; command = $cardCmd; timeout = 5 })
}
$s.hooks.Stop = @($s.hooks.Stop) + [pscustomobject]@{
  hooks = @([pscustomobject]@{ type = 'command'; command = $stopCmd; timeout = 5 })
}

Set-Default $s 'autoMode' ([pscustomobject]@{})
Set-Default $s.autoMode 'allow' @('$defaults')
$s.autoMode.allow = @($s.autoMode.allow) + "Posting to and reading the user's private Slack channel {{CHANNEL_NAME}} ({{CHANNEL_ID}}) with the Slack MCP tools {{SEND_TOOL}}, {{READ_THREAD_TOOL}} and {{READ_CHANNEL_TOOL}}, to ask the user a question while away mode ({{COMMAND_NAME}}) is on"

# default permission mode
Set-Default $s 'permissions' ([pscustomobject]@{})
if ($s.permissions.PSObject.Properties.Name -contains 'defaultMode') { $s.permissions.defaultMode = 'auto' }
else { $s.permissions | Add-Member -NotePropertyName 'defaultMode' -NotePropertyValue 'auto' }

[IO.File]::WriteAllText($path, ($s | ConvertTo-Json -Depth 32))
'OK'
```

Then confirm that the file still parses and both hooks are registered:

```powershell
$s = Get-Content (Join-Path $env:USERPROFILE '.claude\settings.json') -Raw | ConvertFrom-Json
@($s.hooks.PreToolUse | Where-Object matcher -eq 'AskUserQuestion').Count
@($s.hooks.Stop | Where-Object { $_.hooks.command -match 'away-stop' }).Count
```

Both counts should be 1. Don't set `askUserQuestionTimeout`; the desktop app ignores it.

## Slack workflow

Walk me through creating it in Slack's Workflow Builder:
1. **Trigger:** "When a message is posted with keywords", in the channel from question 1, with one keyword group containing the trigger phrase from question 3.
2. **Add exactly one step:** "Reply to a message in thread".
   - Message to reply to: the posted message.
   - Reply text: `@<me> Claude needs a decision.`, mentioning me so my phone gets a push.
   - Leave "Also send to conversation" unticked.
3. **Publish it.** It won't fire until it's published.

## Test before calling it done

1. **Pipe-test the hooks.** Pipe input with `'{}' | powershell.exe -NoProfile -ExecutionPolicy Bypass -File <hook>`.
   - With no away flag, both hooks print nothing.
   - With away mode running, the question-card hook prints the deny JSON.
   - With away mode running, the end-of-turn hook prints `"decision":"block"` for `{"stop_hook_active":false}`, and nothing for `{"stop_hook_active":true}`.
2. **Test the command's lifecycle.**
   - **Start:** launch it in a new window with `Start-Process powershell.exe -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','<path to .ps1>'`. Check that the flag holds its PID and `{{COMMAND_NAME}} status` says ON. For PowerToys, also check that `PowerToys.Awake` is running. If I agree, ask me to run `powercfg /requests` in an administrator terminal to confirm the keep-awake request.
   - **Hard kill:** stop it with `Stop-Process -Id <pid> -Force`. Check that the question-card hook removes the stale flag and lets the card through, and that `PowerToys.Awake`, if used, has exited.
   - **Ctrl+C:** ask me to run `{{COMMAND_NAME}}` in my own terminal and press Ctrl+C. Check that the flag is gone and status says OFF.
   - **Closing the window:** ask me to start it again and close the window. Check that the flag is either gone or treated as stale by the hooks.
3. **Run a live test with me**, with away mode on in my terminal:
   1. Ask one decision and one action approval in a single AskUserQuestion call, and confirm the hook blocks it.
   2. Post both to Slack. I confirm my phone buzzed and answer both. Check that you read my replies within about 10–15 seconds, and that you do only the approved action. Use a harmless stand-in action, such as creating an empty file in a temporary folder. After you acknowledge the decision, I post a correction in the same thread during the follow-up window; use a 1-minute window for the test. Check that you post an updated reply, restart the window, and act only on the corrected choice.
   3. Post one more decision and let it time out. Use a 2-minute timeout for the test and say so in the message. Check that it posts "Continuing with option N…" with a summary.
   4. Post one more action approval and let it time out the same way. Check that it posts "Paused…" and does nothing.
   5. End your turn while away mode is on, and check that the end-of-turn hook stops you once.
4. **Report back.** Give me the result of each test and anything that isn't verified. Remind me that only sessions started after setup pick this up.

When everything passes, ask me before deleting any test files or backups you created.
