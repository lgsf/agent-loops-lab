#!/usr/bin/env bash
# Ralph loop (pattern P1): run a coding-agent CLI on the same prompt file repeatedly, FRESH context each
# time. State lives on disk (repo + TODO file + git), never in the conversation. Bounded + stoppable.
#
# Usage:   ./ralph.sh [PROMPT_FILE]
# Env vars (all optional):
#   MAX_ITERS=25  AGENT_CMD="claude -p"  SLEEP_SECONDS=0
#   DONE_SENTINEL=.loop-done  DONE_MARKER=GOAL_COMPLETE  LOG_DIR=runners/logs
# Stops when: the sentinel file exists, OR the agent prints DONE_MARKER, OR MAX_ITERS is hit.
# Pair with toolkit/prompts/03-goal-loop.md (Option B). COST: see ../guardrails.md.
set -uo pipefail

PROMPT_FILE="${1:-PROMPT.md}"
MAX_ITERS="${MAX_ITERS:-25}"
AGENT_CMD="${AGENT_CMD:-claude -p}"     # or "codex exec"
SLEEP_SECONDS="${SLEEP_SECONDS:-0}"
DONE_SENTINEL="${DONE_SENTINEL:-.loop-done}"
DONE_MARKER="${DONE_MARKER:-GOAL_COMPLETE}"
LOG_DIR="${LOG_DIR:-runners/logs}"

[ -f "$PROMPT_FILE" ] || { echo "Prompt file not found: $PROMPT_FILE" >&2; exit 1; }
[ -f "$DONE_SENTINEL" ] && rm -f "$DONE_SENTINEL"   # clear stale sentinel
mkdir -p "$LOG_DIR"
log="$LOG_DIR/ralph-$(date +%Y%m%d-%H%M%S).log"

echo "Ralph loop: prompt='$PROMPT_FILE' maxIters=$MAX_ITERS agent='$AGENT_CMD' log='$log'"
echo "Stop early any time: create '$DONE_SENTINEL' or press Ctrl-C."

for ((i=1; i<=MAX_ITERS; i++)); do
  if [ -f "$DONE_SENTINEL" ]; then echo "Sentinel '$DONE_SENTINEL' found -> stopping."; break; fi

  banner="===== iter $i / $MAX_ITERS  $(date -Is) ====="
  echo "$banner" | tee -a "$log"

  # Fresh agent run, prompt piped via stdin. $AGENT_CMD is intentionally word-split.
  out="$(cat "$PROMPT_FILE" | $AGENT_CMD 2>&1)"
  printf '%s\n' "$out" | tee -a "$log"

  if printf '%s' "$out" | grep -q -- "$DONE_MARKER"; then
    echo "Marker '$DONE_MARKER' seen in output -> stopping."; break
  fi
  if [ "$SLEEP_SECONDS" -gt 0 ] && [ "$i" -lt "$MAX_ITERS" ]; then sleep "$SLEEP_SECONDS"; fi
done

echo "Ralph loop ended. Full log: $log"
