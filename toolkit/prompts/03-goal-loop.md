# 03 · The linear self-checking loop (`/goal`)

> Pattern **P2**. The simplest durable loop: one thread plugging away at a single task, re-checking at the
> end of every turn "am I actually done?", until the answer is yes. Theo runs these for 12h+ (e.g.
> rewriting Hermes agent in Rust). Different from the [orchestrator](01-orchestrator.md): `/goal` is
> *linear* (one task to completion), not *branching* (creating new work dynamically).

## What it does
Keeps a single agent on one well-defined task across many turns, with an automatic completion check after
each turn, so it doesn't stop early or wander.

## When to use it
"Finish this one thing": a big migration, a rewrite, "make all the tests pass", "get the build green",
"port module X to library Y". The done-condition has to be **checkable**.

## Prerequisites
A harness with a native goal loop (**Claude Code `/goal`**, ~v2.1.139; **Codex** goal threads) — or any
agent, using the harness-agnostic prompt below.

---

## Option A — native `/goal` (preferred)

**Claude Code**
```text
/goal {{GOAL}}

Done when: {{DONE_CONDITION}}
After each turn, verify the done-condition by actually running it (build/tests/command output), not by
guessing. If not done, continue. Stop and ask me only if you're blocked on something I must decide
(secrets, destructive ops, an ambiguous requirement).
```
`/goal` runs across turns until your condition is true; a fast model grades each turn. Stop it anytime
with `/goal stop` (or your harness's equivalent).

**Codex** — start a goal thread with the same body; manage it with `/agent`.

## Option B — harness-agnostic (no native `/goal`)

Paste this to any agent; it makes the loop explicit so even a plain CLI re-checks itself:
```text
TASK: {{GOAL}}
DONE_CONDITION: {{DONE_CONDITION}}   # must be something you can verify by running a command

Work the task. At the END OF EVERY RESPONSE, do this checklist out loud:
  1. Run the check for DONE_CONDITION and paste the real output.
  2. If it passes → write the line "GOAL_COMPLETE" and stop.
  3. If it fails → state the single next concrete step and take it next turn.
Never write "GOAL_COMPLETE" unless step 1's output actually proves it. Don't expand scope beyond TASK.
```
Pair Option B with the [Ralph runner](../runners/ralph.ps1): the runner re-invokes the agent each
iteration and exits when it sees `GOAL_COMPLETE` (or writes a `.loop-done` sentinel).

---

## How to run it
- Interactive: just use `/goal` and leave the session open.
- Overnight / headless: Option B + [`../runners/ralph.ps1`](../runners/ralph.ps1), which loops a fresh
  `claude -p`/`codex exec` until the sentinel appears or `MaxIters` is hit.

## Guardrails
A linear loop with a wrong done-condition runs forever and bills forever. Make `DONE_CONDITION` a real
command, always cap iterations/time, and read [`../guardrails.md`](../guardrails.md).
