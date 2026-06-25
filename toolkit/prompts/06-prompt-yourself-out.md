# 06 · Prompt yourself out of the loop

> The philosophical core of the whole video — and the one thing Theo says to take away:
> **"Find where you have to be involved and see what it takes to prompt yourself out of it."**
> This file turns that into a repeatable self-audit. Run it whenever you notice you're doing the same
> manual step after the agent finishes.

## The idea
You don't start with a grand autonomous system. You start by watching **what you do after the agent
completes a task**, and converting each of those steps into "tell the agent to do that too." Each
conversion removes one human handoff. Stack enough of them and you've built a loop — without ever
*designing* a loop.

> "The spicier way of putting this: we are looking at the code too early. If you're reading your agent's
> code before another agent reviewed it and gave feedback, you're wasting your own time."

## The ladder (from the video)
Theo's own after-the-agent ritual, each rung now delegated:

| Rung | What you used to do by hand | The prompt that removes you |
|---|---|---|
| 1 | Run the dev server | "When you're done, start the dev server." |
| 2 | Check if it actually works | "Then verify it works (use the browser/computer-use) and tell me what you saw." |
| 3 | Commit | "If verification passes, commit with a clear message." |
| 4 | Push + open a PR | "Push and open a PR against {{BASE}} with a summary of the change." |
| 5 | Copy review-bot comments back in | "Watch the PR; address actionable review comments yourself ([02](02-pr-watch-loop.md))." |
| 6 | Ask another tool to review | "Spawn a fresh thread to review your own diff before I look ([01](01-orchestrator.md))." |
| 7 | Merge | Keep this one human for now ([guardrails](../guardrails.md)) — or gate it. |

You don't have to climb all seven. Climb one more than yesterday.

---

## The self-audit prompt

Run this *on yourself* (it's a thinking tool), or literally paste it to your agent to help you spot the
next rung:

```text
I want to remove myself from a step I keep doing manually. Here's my current routine after I prompt you
for a task:
{{LIST_WHAT_YOU_DO_AFTER_THE_AGENT_FINISHES}}
  # e.g.: I run the app, I eyeball it, I commit, I push, I open a PR, I wait for CodeRabbit,
  #       I paste its comments back to you, I ask Codex to review, I paste that back, then I merge.

For each step, tell me:
  1. Can YOU do this step instead of me? (yes / no / partially)
  2. If yes, the exact instruction I'd add to my prompt to make you do it.
  3. What could go wrong if you did it unattended, and the cheapest guardrail for that risk.
Then propose the SINGLE next step I should hand off first — the one with the best
(time-saved ÷ risk) ratio — and write the one-line prompt addition for it.
Don't suggest building skills/plugins/frameworks; keep it to prompt additions and stock harness features.
```

## How to use it
1. The next time you finish prompting an agent, **don't touch the keyboard** — write down every manual
   step you take until the work is merged.
2. Run the self-audit prompt on that list.
3. Add the one suggested instruction to your next task prompt. That's it.
4. Repeat next week. The loops in [01](01-orchestrator.md)–[05](05-morning-triage.md) are just what you
   get after enough rungs.

## Guardrails
Climbing rung 7 (auto-merge) is where this stops being free and starts being dangerous — keep a human
merge gate until you've earned the trust on a low-stakes repo. See [`../guardrails.md`](../guardrails.md).
