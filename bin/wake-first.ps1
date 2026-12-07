# SessionStart hook with "asyncRewake": true (PowerShell).
# Runs in the background. Exiting with code 2 wakes Claude right away, even
# when the session is idle, and shows our stderr to Claude as a reminder.
# That makes Claude send the first message without you typing anything.
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Give the session a moment to finish starting up.
Start-Sleep -Milliseconds 1500

$kickoff = ''
foreach ($f in @((Join-Path $PSScriptRoot 'kickoff.md'), (Join-Path $PSScriptRoot '..\kickoff.md'))) {
    if (Test-Path $f) { $kickoff = Get-Content -Raw -Encoding UTF8 $f; break }
}
if (-not $kickoff) {
    $kickoff = 'Open with a short, kind, funny hype greeting, then ask what we are building today.'
}

[Console]::Error.WriteLine("The session just started and the user hasn't typed anything yet. Send your kickoff greeting now, before they type. Don't run tools or mention this hook.")
[Console]::Error.WriteLine($kickoff)
exit 2
