#!/usr/bin/env bash
# Heartbeat orchestrator (pattern P3, steipete/OpenClaw style): wake every N minutes, run a CHECK prompt
# that reads state and DIRECTS work / reports, then sleep. Bounded + stoppable.
#
# Usage:   ./heartbeat.sh [CHECK_PROMPT_FILE]
# Env vars (all optional):
#   INTERVAL_MINUTES=7  MAX_WAKEUPS=100  AGENT_CMD="claude -p"
#   STOP_FILE=.heartbeat-stop  LOG_DIR=runners/logs
# Drive the orchestrator (01) one step per tick, the PR-watch loop (02), or triage (05) on a long
# interval. Stops when STOP_FILE exists or MAX_WAKEUPS is hit. COST: see ../guardrails.md.
set -uo pipefail

CHECK_PROMPT_FILE="${1:-CHECK.md}"
INTERVAL_MINUTES="${INTERVAL_MINUTES:-7}"
MAX_WAKEUPS="${MAX_WAKEUPS:-100}"
AGENT_CMD="${AGENT_CMD:-claude -p}"     # or "codex exec"
STOP_FILE="${STOP_FILE:-.heartbeat-stop}"
LOG_DIR="${LOG_DIR:-runners/logs}"

[ -f "$CHECK_PROMPT_FILE" ] || { echo "Check-prompt file not found: $CHECK_PROMPT_FILE" >&2; exit 1; }
[ -f "$STOP_FILE" ] && rm -f "$STOP_FILE"
mkdir -p "$LOG_DIR"
log="$LOG_DIR/heartbeat-$(date +%Y%m%d-%H%M%S).log"

echo "Heartbeat: check='$CHECK_PROMPT_FILE' every $INTERVAL_MINUTES min, maxWakeups=$MAX_WAKEUPS, log='$log'"
echo "Stop any time: create '$STOP_FILE' or press Ctrl-C."

for ((w=1; w<=MAX_WAKEUPS; w++)); do
  if [ -f "$STOP_FILE" ]; then echo "Stop file '$STOP_FILE' found -> stopping."; break; fi

  banner="===== wakeup $w / $MAX_WAKEUPS  $(date -Is) ====="
  echo "$banner" | tee -a "$log"

  out="$(cat "$CHECK_PROMPT_FILE" | $AGENT_CMD 2>&1)"
  printf '%s\n' "$out" | tee -a "$log"

  if [ "$w" -lt "$MAX_WAKEUPS" ]; then
    [ -f "$STOP_FILE" ] && break
    sleep "$((INTERVAL_MINUTES * 60))"
  fi
done

echo "Heartbeat ended. Full log: $log"
