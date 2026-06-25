# Pattern catalog — the loop shapes, distilled

The reusable shapes behind the video and its sources. Each maps to a runnable artifact in
[`../toolkit/`](../toolkit/README.md). Read [`00-source-video.md`](00-source-video.md) for the story and
[`01-referenced-sources.md`](01-referenced-sources.md) for where each came from.

The thesis in one line: **stop hand-prompting agents; design loops that prompt agents — and automate the
work you do *after* an agent finishes.**

---

## The catalog

| # | Pattern | One-liner | Use when | Core mechanic | Implements |
|---|---|---|---|---|---|
| P1 | **Brute-force (Ralph)** | Run the agent on the same prompt file forever, fresh context each time | Grind work, greenfield, "just keep going" | `while: agent < PROMPT.md`; state on disk + git | [ralph runner](../toolkit/runners/ralph.ps1) |
| P2 | **Linear self-checking (`/goal`)** | One thread keeps going until it grades itself done | A single big task with a clear done-condition | end-of-turn "done? if not, continue" check | [03-goal-loop](../toolkit/prompts/03-goal-loop.md) |
| P3 | **Heartbeat orchestrator** | Wake every N min, read state, direct work to threads | Long-lived steering / maintenance across repos | timer → poll → dispatch (steipete/OpenClaw) | [heartbeat runner](../toolkit/runners/heartbeat.ps1) |
| P4 | **PR-watch & address** | Watch a PR, fix review-bot comments, re-review until approved | Any single PR under automated review | poll `gh` comments → fix → push → repeat | [02-pr-watch-loop](../toolkit/prompts/02-pr-watch-loop.md) |
| P5 | **Dynamic stacked-PR orchestrator** ⭐ | A loop that spawns sub-loops: plan → PR → review-loop → merge → next | Multi-PR work that needs its own breakdown | agent designs the workflow; sub-threads per PR | [01-orchestrator](../toolkit/prompts/01-orchestrator.md) |
| P6 | **Plan-then-spawn (HTML plan)** | Agent writes a phone-readable plan, you skim, then it executes | Before any non-trivial multi-step run | emit `<topic>-plan.html`, gate on it | [04-html-plan](../toolkit/prompts/04-html-plan.md) |
| P7 | **Monitor-and-report** | Watch external state, ping you only when something matters | PRs to merge, issues, deals, CI, releases | poll source → filter → notify (Discord/file) | [05-morning-triage](../toolkit/prompts/05-morning-triage.md) |
| P8 | **Worktree / cross-machine offload** | Run loops in isolated worktrees, ideally on a spare machine | Anything that shouldn't block your main work | `git worktree` / `claude --worktree`; ssh | [guardrails](../toolkit/guardrails.md) |

⭐ = the centerpiece of the video. "I asked the model if I could make this loop and it made a loop that
makes sub-loops dynamically."

---

## P5 in detail — the star

The headline demo. The shape:

```
GOAL (one project, too big for one PR)
  └─ agent decides the breakdown itself (stacked vs parallel) — NOT hardcoded
      └─ writes an HTML plan per piece (P6)
          └─ heartbeat workflow, per piece:
               1. spawn thread → implement in an isolated worktree → file PR
               2. spawn thread → review the PR on each new SHA head
               3. loop: address review comments → push → re-review  (P4)
               4. MERGE GATE  → merge
               5. pull latest main → trigger the next piece
```

Why it's different from a hardcoded "1 change → 1 reviewer → back-and-forth" pipeline: **the shape of the
loop is generated from the shape of the work.** The model decided there were ~3–4 PRs, that they were
mostly stacked with some parallelism, and built a heartbeat poller around that specific structure.

---

## Static vs dynamic — why Theo dismisses persona skills

| Static (he dislikes) | Dynamic (he praises) |
|---|---|
| Pre-written persona skills: "adversarial reviewer", "security reviewer", "explorer" in markdown | Agent builds the roles/context it needs, on the fly, per problem |
| Fixed pipeline: every change → the same reviewer → the same loop | Workflow generated to fit *this* problem's shape |
| Like a template where every file is pre-created and you just edit | Like writing the code that fits the actual task |
| Misses the point of agents | *Is* the point of agents: dynamism |

> "The idea of predefining personas to go do things in your codebase fundamentally misses the cool part
> of agents… It's dynamic." Career analogy: the best teams never forced work into the static agile
> waterfall shape — they **built a custom shape around the problem.** Agents now let the loop's shape be
> generated to fit the work.

This is a real tension, not gospel: pre-defined sub-agents/skills (which this very harness ships) are
great for *repeatable* org standards. Theo's point is narrower — don't *pre-script the orchestration* of
exploratory work; let the model compose it.

---

## How these compose

- **P6 → P5:** always make the agent write the HTML plan before the orchestrator spawns work. The plan is
  your cheap, early intervention point (and your phone-readable record).
- **P4 inside P5:** each PR the orchestrator files runs its own PR-watch loop.
- **P2 vs P5:** `/goal` is a *linear* never-ending push on one task; P5 is *branching* — it creates new
  work dynamically. Use `/goal` for "finish this one thing"; use P5 for "deliver this multi-part project."
- **P8 under everything:** every loop that mutates code runs in an isolated worktree so a wrong path
  can't block or corrupt your main tree. Offload to a spare machine when you can.
- **P3/P7 around everything:** a heartbeat can *own* multiple P5/P2 loops and report via P7.

---

## Economics & guardrails (summary — full version in [guardrails.md](../toolkit/guardrails.md))

- **Loops burn far more tokens.** A wrong path runs *longer*, so it costs *more*. Real example from the
  video: 3M+ tokens / 8 hours to address three small review comments.
- **Only viable on flat-rate subscription plans.** "If you're paying API prices, you probably shouldn't
  be doing loops yet."
- **Non-negotiable rails:** isolated worktree per loop · scope fences in the prompt · a **human merge
  gate** on anything that matters · explicit **kill conditions** (max iterations, sentinel file, cost
  cap) · never point an autonomous loop at prod with many users (yet).

---

## The one big takeaway

> Find where **you** are still the one in the loop — the manual step you take *after* the agent finishes —
> and prompt yourself out of it. Run/verify/commit/push/open-PR/address-review/merge are all steps the
> agent can take. The self-audit that turns this into action is
> [06-prompt-yourself-out.md](../toolkit/prompts/06-prompt-yourself-out.md).
