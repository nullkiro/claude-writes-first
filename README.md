# claude-writes-first 👋

Make Claude Code talk first. You open a session and Claude says hi before you type anything.

## The honest part (read this, it's short)

Claude Code doesn't have a "start talking by yourself" switch for interactive sessions. A `SessionStart` hook can only add a note to Claude's context. It can't start a turn by itself. Claude still waits for a first message.

So this repo uses two pieces together:

| Piece | What it does | Where it works |
|---|---|---|
| `bin/claude-first` launcher | Starts `claude` with a tiny kickoff message already sent, so Claude replies first. **This is the part where Claude really writes first.** | Terminal (PowerShell, Git Bash, macOS, Linux) |
| `SessionStart` hook | Adds the kickoff instructions to context at startup, so even a plain `hi` or `.` gets the full hype greeting. | Everywhere hooks run, including the desktop app |

In the Claude desktop app you can't pass a first prompt, so the hook is the best you get there: type anything (even `.`) and Claude opens with the greeting.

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
          { "type": "command", "command": "bash ~/claude-writes-first/.claude/hooks/write-first.sh" }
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
