# SessionStart hook (PowerShell): prints the kickoff instructions.
# Claude Code adds a SessionStart hook's plain stdout to Claude's context.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Look next to this script first, then at the repo root.
$candidates = @(
    (Join-Path $PSScriptRoot 'kickoff.md'),
    (Join-Path $PSScriptRoot '..\..\kickoff.md')
)
$file = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($file) {
    Get-Content -Raw -Encoding UTF8 $file
} else {
    'SESSION KICKOFF: open your first reply with a short, kind, funny hype greeting, then ask what we are building today.'
}
exit 0
