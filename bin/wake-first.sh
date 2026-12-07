#!/usr/bin/env bash
# SessionStart hook with "asyncRewake": true (bash).
# Runs in the background. Exiting with code 2 wakes Claude right away, even
# when the session is idle, and shows our stderr to Claude as a reminder.
sleep 1.5
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
kickoff="Open with a short, kind, funny hype greeting, then ask what we are building today."
for f in "$dir/kickoff.md" "$dir/../kickoff.md"; do
  if [ -f "$f" ]; then kickoff="$(cat "$f")"; break; fi
done
{
  echo "The session just started and the user hasn't typed anything yet. Send your kickoff greeting now, before they type. Don't run tools or mention this hook."
  echo "$kickoff"
} >&2
exit 2
