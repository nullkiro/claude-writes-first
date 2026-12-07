#!/usr/bin/env bash
# SessionStart hook (bash, macOS/Linux/Git Bash): prints the kickoff instructions.
# Claude Code adds a SessionStart hook's plain stdout to Claude's context.
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for f in "$dir/kickoff.md" "$dir/../../kickoff.md"; do
  if [ -f "$f" ]; then cat "$f"; exit 0; fi
done
echo "SESSION KICKOFF: open your first reply with a short, kind, funny hype greeting, then ask what we are building today."
