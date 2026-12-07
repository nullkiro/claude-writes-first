# claude-first: start Claude Code so Claude literally talks first.
# Usage:  claude-first.ps1 [any extra claude args]
# It starts an interactive session with a tiny kickoff ping as the first
# message, plus the kickoff instructions in the system prompt, so Claude
# greets you before you type anything.
$ErrorActionPreference = 'Stop'

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Error "claude CLI not found on PATH. Install Claude Code first: https://code.claude.com/docs"
    exit 1
}

$kickoffFile = Join-Path $PSScriptRoot '..\kickoff.md'
$kickoff = if (Test-Path $kickoffFile) {
    Get-Content -Raw -Encoding UTF8 $kickoffFile
} else {
    'You talk first: open with a short, kind, funny hype greeting, then ask what we are building today.'
}

$ping = if ($env:CLAUDE_FIRST_PING) { $env:CLAUDE_FIRST_PING } else { '(kickoff ping: you go first)' }

& claude --append-system-prompt $kickoff $ping @args
exit $LASTEXITCODE
