# Guardrails — cost & safety

Loops are powerful because they let agents do *more* unattended. That's also exactly why they can burn a
lot of money and do damage if you're careless. Read this once before your first overnight run.

## The economics (why loops only make sense on the right plan)

- **Loops burn far more tokens than hand-prompting.** And the failure mode is asymmetric: if a loop goes
  down a *wrong* path, it stays there *longer*, so a bad run costs **more**, not less. The video's real
  example: an Opus workflow that ran **8 hours and 3M+ tokens to address three small review comments.**
- **Only viable on flat-rate subscription plans.** Theo: *"If you're paying API prices, you probably
  shouldn't be doing loops yet."* On a $200 subscription, all his looping sat at ~29% of the weekly
  limit; the same work at API prices would be brutal.
- **Flip side:** on a subscription, unused limit is wasted money — so *if* you're on the expensive plan
  and not close to maxing it, looping more is "free" capacity. Treat the limit as a budget, not a wall.
- **Practical rule for this repo:** use a subscription account; never point these loops at a metered API
  key you pay per-token for unless you've set a hard spend cap you're comfortable losing.

## The hard safety checklist

Before any unattended loop:

- [ ] **Isolated worktree.** Run each loop in its own `git worktree` (`claude --worktree`) so a wrong
      path can't corrupt or block your main tree. Ideally on a **spare machine** (Theo ran his on another
      box on his network). The worktree is disposable — that's the point.
- [ ] **Scope fence.** The prompt names exactly which files/dirs the loop may touch. Anything outside →
      stop and ask. (Built into [01-orchestrator.md](prompts/01-orchestrator.md)'s HARD RAILS.)
- [ ] **Human merge gate.** Default `MERGE_POLICY = human-approves`. A human approves anything that
      matters. Auto-merge only on a low-stakes repo after you've watched the loop behave, and only under
      explicit conditions (green CI + approval + no unresolved actionable comments).
- [ ] **Kill conditions, always.** Every loop is bounded: `-MaxIters` / `-MaxWakeups` on the runners,
      `MAX_ITERS` / `MAX_PRS` in the prompts, plus a **sentinel file** (`.loop-done` / `.heartbeat-stop`)
      and Ctrl-C. Decide the cap *before* you start.
- [ ] **Never on prod with real users.** Theo is explicit: don't run autonomous loops on production
      codebases serving millions of people — *"at least not yet."* Personal/side projects and isolated
      branches only.
- [ ] **Never destructive-by-default.** The prompts forbid force-push, direct pushes to the default
      branch, and merging/closing PRs the human didn't gate. Keep it that way.
- [ ] **Triage hard against nit-spirals.** Chatty review bots (CodeRabbit) can send a loop into an
      expensive spiral over style nits. Tell the loop to fix *actionable* issues only and cap review
      rounds (`MAX_ITERS` in [02-pr-watch-loop.md](prompts/02-pr-watch-loop.md)).
- [ ] **Leave a trail.** Every loop writes `docs/plans/LOOP-LOG.md` and/or `runners/logs/*.log` so you
      can see what happened while you were away — and catch a runaway early.

## Cheapest interventions (do these, they're free)
1. **Review the [HTML plan](prompts/04-html-plan.md) before execution.** Catching a wrong direction on
   your phone costs nothing; catching it after 3M tokens costs real money.
2. **Watch the first 2–3 iterations** of any new loop before walking away.
3. **Start with tiny caps** (`-MaxIters 3`, `MAX_PRS 1`) and raise them once it behaves.

## If a loop misbehaves
- Drop the sentinel: `New-Item .loop-done` / `touch .heartbeat-stop` (or Ctrl-C).
- Inspect `runners/logs/` and `docs/plans/LOOP-LOG.md`.
- The worktree contains the damage — delete the branch/worktree; your main tree is untouched.
