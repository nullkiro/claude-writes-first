# claude-writes-first 👋

Make Claude Code talk first. You open a session and Claude says hi before you type anything.

## How Claude ends up talking first

A normal `SessionStart` hook can only add a note to Claude's context. Claude still waits for you. But Claude Code also has **`asyncRewake`** hooks. They run in the background, and when one exits with code 2 it "wakes Claude immediately even when the session is idle". This repo uses that to make Claude send the first message on its own.

| Piece | What it does | Where it works |
|---|---|---|
| `bin/wake-first.ps1` / `.sh` (asyncRewake hook) | Waits ~1.5s after startup, then exits 2 with the kickoff text. Claude wakes up and greets you **before you type anything**. | Anywhere hooks run, including the desktop app |
| `.claude/hooks/write-first.*` (normal hook) | Adds the kickoff note to context. This is the backup: if the wake doesn't fire, your first `hi` or `.` still gets the greeting. | Anywhere hooks run |
| `bin/claude-first` launcher | Starts `claude` with a tiny kickoff message already sent. | Terminal |

> The asyncRewake route is documented, but the docs don't spell out exactly how it behaves at session start. If Claude doesn't greet you on its own, the backup hook and the launcher still work.

## What Claude says

Whatever's in [`kickoff.md`](kickoff.md). Out of the box it's a short Gen Z hype greeting that ends by asking what we're cooking today. Edit that file to change the vibe. Both the hook and the launcher read it.

## Install

### 1. Get the repo

```powershell
git clone https://github.com/<you>/claude-writes-first.git $HOME\claude-writes-first
```

### 2a. Launcher (Claude really talks first)

**Windows PowerShell.** Add a `claude-first` command to your profile:

```powershell
Add-Content $PROFILE "`nfunction claude-first { & `"$HOME\claude-writes-first\bin\claude-first.ps1`" @args }"
```

Open a new terminal, `cd` into any project, and run:

```powershell
claude-first
```

**macOS / Linux / Git Bash:**

```bash
chmod +x ~/claude-writes-first/bin/claude-first
ln -s ~/claude-writes-first/bin/claude-first ~/.local/bin/claude-first
claude-first
```

Extra args go straight through to `claude`, for example `claude-first --model opus`.
Want a different first message? Set `CLAUDE_FIRST_PING`, like `$env:CLAUDE_FIRST_PING = "yo"`.

### 2b. Hook (one project)

Copy `.claude/settings.json`, `.claude/hooks/`, and `kickoff.md` into a project. Then start Claude Code there.

### 2c. Hook (every project)

Copy `kickoff.md` into `.claude/hooks/`, so the script finds it sitting next to it. Then merge this into your user settings, `~/.claude/settings.json`:

**Windows:**

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup",
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe",
            "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "C:/Users/<you>/claude-writes-first/.claude/hooks/write-first.ps1"]
          },
          {
            "type": "command",
            "command": "powershell.exe",
            "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "C:/Users/<you>/claude-writes-first/bin/wake-first.ps1"],
            "asyncRewake": true,
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

**macOS / Linux:**

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup",
        "hooks": [
          { "type": "command", "command": "bash ~/claude-writes-first/.claude/hooks/write-first.sh" },
          { "type": "command", "command": "bash ~/claude-writes-first/bin/wake-first.sh", "asyncRewake": true, "timeout": 30 }
        ]
      }
    ]
  }
}
```

`"matcher": "startup"` means it only fires on brand-new sessions. It stays quiet on `--resume`, `/clear`, and compaction. Add `|resume` if you want a greeting when you come back too.

## Files

```
kickoff.md                     what Claude should say first (edit me)
bin/claude-first.ps1           launcher, Windows PowerShell
bin/claude-first               launcher, bash
bin/wake-first.ps1 / .sh       asyncRewake hook that makes Claude greet you unprompted
.claude/settings.json          project hook config (Windows/PowerShell)
.claude/hooks/write-first.ps1  hook script, PowerShell
.claude/hooks/write-first.sh   hook script, bash
```

## How it works

- **Hook:** Claude Code adds a `SessionStart` hook's plain stdout to Claude's context. The script just prints `kickoff.md`.
- **Launcher:** `claude "<prompt>"` starts an interactive session with that prompt as the first message. The launcher sends a tiny ping and puts `kickoff.md` in `--append-system-prompt`, so Claude's first reply is the greeting.
- Headless (`claude -p`) runs also support a `SessionStart` output field called `initialUserMessage`. This repo doesn't need it because the launcher covers the interactive case.

## Troubleshooting

- **No greeting:** run `/hooks` in Claude Code and check that the SessionStart hook shows up. Then run the script by hand. It should print the kickoff text.
- **"running scripts is disabled":** the hook already passes `-ExecutionPolicy Bypass`. For the launcher, run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once.
- **`claude` not found:** the launcher needs the Claude Code CLI on your PATH. The desktop app doesn't put it there.

## License

MIT
