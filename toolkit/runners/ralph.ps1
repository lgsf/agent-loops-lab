<#
.SYNOPSIS
  Ralph loop (pattern P1): run a coding-agent CLI on the same prompt file repeatedly, with a FRESH
  context every iteration. State that must survive lives on disk (the repo, a TODO file, git history) —
  never in the conversation. Bounded by -MaxIters and stoppable via a sentinel so it can't run away.

.DESCRIPTION
  Each iteration pipes the prompt file into the agent (default `claude -p`, i.e. headless one-shot).
  The loop stops when ANY of these is true:
    * the -DoneSentinel file exists (your prompt should `touch` it when the goal is met), OR
    * the agent's output contains -DoneMarker (default "GOAL_COMPLETE"), OR
    * -MaxIters is reached.
  Pair this with toolkit/prompts/03-goal-loop.md (Option B), which tells the agent to emit GOAL_COMPLETE
  / write the sentinel when its done-condition actually passes.

.EXAMPLE
  ./ralph.ps1 -PromptFile PROMPT.md -MaxIters 30
.EXAMPLE
  ./ralph.ps1 -PromptFile PROMPT.md -AgentCmd 'codex exec' -SleepSeconds 5

.NOTES
  COST: every iteration is a full agent run. Read ../guardrails.md before long runs.
#>
[CmdletBinding()]
param(
  [string]$PromptFile   = "PROMPT.md",
  [int]   $MaxIters     = 25,
  [string]$AgentCmd     = 'claude -p',        # or 'codex exec'
  [int]   $SleepSeconds = 0,
  [string]$DoneSentinel = ".loop-done",
  [string]$DoneMarker   = "GOAL_COMPLETE",
  [string]$LogDir       = "runners/logs"
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $PromptFile)) { Write-Error "Prompt file not found: $PromptFile"; exit 1 }
if (Test-Path $DoneSentinel) { Remove-Item $DoneSentinel -Force }   # clear a stale sentinel from a prior run
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Force -Path $LogDir | Out-Null }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$log   = Join-Path $LogDir "ralph-$stamp.log"

# Split "claude -p" into exe + arg array (handles 1+ tokens safely).
$parts = $AgentCmd.Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
$exe   = $parts[0]
$rest  = if ($parts.Length -gt 1) { $parts[1..($parts.Length-1)] } else { @() }

Write-Host "Ralph loop: prompt='$PromptFile' maxIters=$MaxIters agent='$AgentCmd' log='$log'"
Write-Host "Stop early any time: create '$DoneSentinel' or press Ctrl-C."

for ($i = 1; $i -le $MaxIters; $i++) {
  if (Test-Path $DoneSentinel) { Write-Host "Sentinel '$DoneSentinel' found -> stopping."; break }

  $banner = "===== iter $i / $MaxIters  $(Get-Date -Format o) ====="
  Write-Host $banner
  Add-Content -Path $log -Value $banner

  # Fresh agent run, prompt piped via stdin (the classic `cat PROMPT.md | agent`).
  $output = (Get-Content -Raw -Path $PromptFile | & $exe @rest 2>&1 | Out-String)
  Write-Host $output
  Add-Content -Path $log -Value $output

  if ($output -match [regex]::Escape($DoneMarker)) {
    Write-Host "Marker '$DoneMarker' seen in output -> stopping."
    break
  }
  if ($SleepSeconds -gt 0 -and $i -lt $MaxIters) { Start-Sleep -Seconds $SleepSeconds }
}

Write-Host "Ralph loop ended. Full log: $log"
