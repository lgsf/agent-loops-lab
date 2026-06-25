<#
.SYNOPSIS
  Heartbeat orchestrator (pattern P3, steipete/OpenClaw style): wake every N minutes, run a CHECK prompt
  that reads current state and DIRECTS work / reports, then sleep again. Bounded by -MaxWakeups and
  stoppable via a sentinel.

.DESCRIPTION
  Each wakeup pipes the check-prompt file into the agent (default `claude -p`). Use this to drive the
  dynamic orchestrator (toolkit/prompts/01-orchestrator.md) one step per tick, to run the PR-watch loop
  (02), or to run morning triage (05) on a long interval. Stops when the -StopFile exists or -MaxWakeups
  is reached.

.EXAMPLE
  ./heartbeat.ps1 -CheckPromptFile CHECK.md -IntervalMinutes 7 -MaxWakeups 80
.EXAMPLE
  ./heartbeat.ps1 -CheckPromptFile triage.md -IntervalMinutes 720   # twice a day

.NOTES
  COST: one agent run per wakeup, indefinitely until bounded. Read ../guardrails.md.
#>
[CmdletBinding()]
param(
  [string]$CheckPromptFile = "CHECK.md",
  [int]   $IntervalMinutes = 7,
  [int]   $MaxWakeups      = 100,
  [string]$AgentCmd        = 'claude -p',   # or 'codex exec'
  [string]$StopFile        = ".heartbeat-stop",
  [string]$LogDir          = "runners/logs"
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $CheckPromptFile)) { Write-Error "Check-prompt file not found: $CheckPromptFile"; exit 1 }
if (Test-Path $StopFile) { Remove-Item $StopFile -Force }
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Force -Path $LogDir | Out-Null }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$log   = Join-Path $LogDir "heartbeat-$stamp.log"

$parts = $AgentCmd.Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
$exe   = $parts[0]
$rest  = if ($parts.Length -gt 1) { $parts[1..($parts.Length-1)] } else { @() }

Write-Host "Heartbeat: check='$CheckPromptFile' every $IntervalMinutes min, maxWakeups=$MaxWakeups, log='$log'"
Write-Host "Stop any time: create '$StopFile' or press Ctrl-C."

for ($w = 1; $w -le $MaxWakeups; $w++) {
  if (Test-Path $StopFile) { Write-Host "Stop file '$StopFile' found -> stopping."; break }

  $banner = "===== wakeup $w / $MaxWakeups  $(Get-Date -Format o) ====="
  Write-Host $banner
  Add-Content -Path $log -Value $banner

  $output = (Get-Content -Raw -Path $CheckPromptFile | & $exe @rest 2>&1 | Out-String)
  Write-Host $output
  Add-Content -Path $log -Value $output

  if ($w -lt $MaxWakeups) {
    if (Test-Path $StopFile) { break }
    Start-Sleep -Seconds ($IntervalMinutes * 60)
  }
}

Write-Host "Heartbeat ended. Full log: $log"
