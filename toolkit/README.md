# The toolkit — our own version of "writing loops"

This is the synthesized, runnable version of the workflow from Theo's video, distilled to its lean
essence (he uses *almost no* custom tooling — the unlock is the **mindset**, not a framework). Two layers:

1. **In-harness prompts** ([`prompts/`](prompts/01-orchestrator.md)) — paste-ready text you give Claude
   Code / Codex. This is where the real power is; the loops run inside your agent harness.
2. **External runners** ([`runners/`](runners/README.md)) — tiny PowerShell/bash loop engines for running
   an agent **headless / overnight / on a spare machine**.

## The one idea
> Stop hand-prompting agents. **Design loops that prompt agents** — and automate the work you do *after*
> the agent finishes. Start by [prompting yourself out of one manual step](prompts/06-prompt-yourself-out.md);
> stack enough and you've built a loop without ever "designing" one.

## Which prompt / runner do I use when?

| Your situation | Use |
|---|---|
| "I keep doing the same manual step after the agent finishes" | [06 · prompt-yourself-out](prompts/06-prompt-yourself-out.md) — the starting point |
| One big multi-PR feature I'd normally babysit all weekend | [01 · orchestrator](prompts/01-orchestrator.md) ⭐ |
| A single PR under automated review | [02 · pr-watch loop](prompts/02-pr-watch-loop.md) |
| "Finish this one thing" (migration, rewrite, make tests pass) | [03 · goal loop](prompts/03-goal-loop.md) |
| Before any non-trivial run — see the plan first | [04 · HTML plan](prompts/04-html-plan.md) |
| Daily "what's mergeable / stuck?" across my repos | [05 · morning triage](prompts/05-morning-triage.md) |
| Grind/greenfield work, "just keep going" | [Ralph runner](runners/ralph.ps1) (+ [03](prompts/03-goal-loop.md) Option B) |
| Long-lived steering / poll-and-direct across repos | [Heartbeat runner](runners/heartbeat.ps1) |
| Anything unattended | always inside a [worktree](guardrails.md), always [bounded](guardrails.md) |

## The patterns behind them
Named and compared in [`../research/02-pattern-catalog.md`](../research/02-pattern-catalog.md). The
centerpiece is **P5**, the dynamic stacked-PR orchestrator — *a loop that makes sub-loops dynamically.*

## Before you run anything unattended
Read [`guardrails.md`](guardrails.md). Short version: subscription plan (not API), isolated worktree,
human merge gate, hard caps + a kill sentinel, never on prod-with-real-users.

## Start here
New to this? Open [`../EXAMPLES.md`](../EXAMPLES.md) for an end-to-end walkthrough on a stuck side project.
