# claude-writes-first 👋

Make Claude Code talk first. Run `claude-first` in a terminal and Claude says hi before you type anything.

## How it works

`claude "<prompt>"` starts an interactive Claude Code session with that prompt already sent. The `claude-first` launcher uses that. It sends a tiny kickoff ping and puts [`kickoff.md`](kickoff.md) in `--append-system-prompt`, so Claude's first reply is the greeting. You open the terminal and Claude talks first. That's all there is to it.

There's also an optional `SessionStart` hook. It adds the kickoff note to Claude's context, so in places where the launcher can't run, your first `hi` or `.` still gets the full greeting.

## The honest part

- **Desktop app:** Claude can't talk first in the Claude desktop app. It doesn't start Claude until you send your first message, so hooks (including `asyncRewake` ones) have nothing to wake up. We tested this. The hook gets you the greeting after you type `.`, and that's as close as the app can get.
- **Plain `claude`:** hooks alone can't start a turn. A `SessionStart` hook only adds context. That's why the launcher exists.

## What Claude says

Whatever's in [`kickoff.md`](kickoff.md). Out of the box it's a short Gen Z hype greeting that ends by asking what we're cooking today. Edit that file to change the vibe. The launcher and the hook both read it.

## Install

You need the [Claude Code CLI](https://code.claude.com/docs) on your PATH. The desktop app doesn't add it.

### 1. Get the repo

```powershell
git clone https://github.com/<you>/claude-writes-first.git $HOME\claude-writes-first
```

### 2. Launcher

**Windows.** `bin\claude-first.cmd` works from PowerShell and cmd with any execution policy. Put the `bin` folder on your PATH:

```powershell
[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path','User') + ";$HOME\claude-writes-first\bin", 'User')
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
Want a different ping? Set `CLAUDE_FIRST_PING`, like `$env:CLAUDE_FIRST_PING = "yo"`.

### 3. Optional: hook for one project

Copy `.claude/settings.json`, `.claude/hooks/`, and `kickoff.md` into a project.

### 3b. Optional: hook for every project

Copy `kickoff.md` into `.claude/hooks/` so the script finds it next to itself. Then merge this into `~/.claude/settings.json`:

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

`"matcher": "startup"` means the hook only fires on brand-new sessions.

## Files

```
kickoff.md                     what Claude should say first (edit me)
bin/claude-first.cmd           launcher, Windows (cmd + PowerShell, any execution policy)
lib/claude-first.ps1           launcher logic, PowerShell (called by the .cmd)
bin/claude-first               launcher, bash
.claude/settings.json          optional project hook config (Windows)
.claude/hooks/write-first.ps1  optional hook script, PowerShell
.claude/hooks/write-first.sh   optional hook script, bash
```

## Troubleshooting

- **`claude` not found:** install the Claude Code CLI and open a new terminal.
- **`claude-first` not found:** open a new terminal after changing PATH.
- **No greeting from the hook:** run `/hooks` in Claude Code and check that the SessionStart hook is listed.

## License

MIT
