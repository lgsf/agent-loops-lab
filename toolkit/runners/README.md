# Runners — external loop engines

Two tiny, bounded loop engines for running agents **headless / overnight / on a spare machine**, in
PowerShell (Windows-first) and bash. They are deliberately dumb: they just re-invoke an agent CLI; the
*behavior* lives in the prompt file you point them at (see [`../prompts/`](../prompts/01-orchestrator.md)).

| Runner | Pattern | What it does |
|---|---|---|
| `ralph.ps1` / `ralph.sh` | [P1](../../research/02-pattern-catalog.md) | Feed `PROMPT.md` to the agent, fresh context, over and over until done/capped |
| `heartbeat.ps1` / `heartbeat.sh` | [P3](../../research/02-pattern-catalog.md) | Wake every N minutes, run a check/steer prompt, sleep, repeat |

## Prerequisites
- An agent CLI on PATH: **Claude Code** (`claude -p "<prompt>"`, headless) or **Codex** (`codex exec`).
  Default is `claude -p`; override with `-AgentCmd 'codex exec'` (PS) or `AGENT_CMD="codex exec"` (bash).
- For repo loops: **`git`** and an authenticated **`gh`**.
- A **subscription plan**, not API pricing — see [`../guardrails.md`](../guardrails.md).

## Run them

**Windows / PowerShell**
```powershell
# brute-force loop on PROMPT.md, max 30 iterations
./ralph.ps1 -PromptFile PROMPT.md -MaxIters 30

# heartbeat every 7 minutes, at most 80 wakeups, driving the orchestrator
./heartbeat.ps1 -CheckPromptFile CHECK.md -IntervalMinutes 7 -MaxWakeups 80
```
(If scripts are blocked: `powershell -ExecutionPolicy Bypass -File .\ralph.ps1 ...`.)

**bash / macOS / Linux / Git-Bash**
```bash
chmod +x ralph.sh heartbeat.sh
MAX_ITERS=30 ./ralph.sh PROMPT.md
INTERVAL_MINUTES=7 MAX_WAKEUPS=80 ./heartbeat.sh CHECK.md
```

## How to stop a loop
- **Sentinel file** (preferred, clean): `ralph` stops when `.loop-done` exists; `heartbeat` stops when
  `.heartbeat-stop` exists. Have your prompt create it when the goal is met (`touch .loop-done`), or
  create it yourself from another terminal.
- **Done marker:** `ralph` also stops if the agent's output contains `GOAL_COMPLETE` (see
  [03-goal-loop.md](../prompts/03-goal-loop.md), Option B).
- **Ctrl-C** always works.
- Every run is bounded by `-MaxIters` / `-MaxWakeups` (defaults 25 / 100) so nothing runs forever by
  accident.

## ⚠️ Cost warning
Each iteration / wakeup is a **full agent run**. A loop that goes down a wrong path keeps paying for it —
the video's cautionary tale is 3M+ tokens / 8 hours to fix three comments. Before any unattended run:
start with a small `-MaxIters`, watch the first few iterations, isolate the work in a git worktree, and
read [`../guardrails.md`](../guardrails.md). Logs land in `runners/logs/` (git-ignored).
