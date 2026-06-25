# 02 · PR-watch & address loop

> Pattern **P4**. The first loop Theo actually shipped: stop copy-pasting review-bot comments into the
> agent — tell the agent to watch the PR and address them itself, until it's approved.

## What it does
Given a filed PR, the agent polls for review feedback (from review bots and/or a reviewer thread),
addresses each actionable comment, pushes the fix, lets the bots re-review the new commit, and repeats
until the PR is approved or there's nothing actionable left.

## When to use it
Any single PR that's under automated review. It's also the inner loop of the
[orchestrator](01-orchestrator.md) (step *d*). Great to leave running on an isolated worktree / spare
machine while you do other things.

## Prerequisites
- `gh` authenticated; the PR exists.
- At least one feedback source: a review bot installed on the repo (CodeRabbit / Greptile / Macroscope)
  or a second agent thread that reviews on command.

---

## The prompt

```text
PR: #{{PR}}
REPO: {{REPO}}
REVIEW_BOTS: {{REVIEW_BOTS}}        # e.g. "coderabbitai, greptile" — or "none, use a self-review thread"
APPROVAL_CONDITION: {{APPROVAL_CONDITION}}   # e.g. "at least 1 approval AND no unresolved actionable comments"
MAX_ITERS: {{MAX_ITERS}}            # hard cap on review rounds, e.g. 6

Watch PR #{{PR}} on {{REPO}} and drive it to approval. Loop:

1. READ feedback for the current head commit:
     gh pr view {{PR}} --repo {{REPO}} --comments
     gh api repos/{{REPO}}/pulls/{{PR}}/comments        # inline review comments (JSON)
     gh pr checks {{PR}} --repo {{REPO}}                 # CI + bot check status
     gh pr view {{PR}} --repo {{REPO}} --json reviews    # approval states
   If REVIEW_BOTS = none: spawn a fresh thread to review the diff for correctness, security, and test gaps.

2. TRIAGE each comment into: ACTIONABLE (real bug / correctness / security / missing test) vs
   NIT (style/preference). Address all ACTIONABLE ones. Skip nits unless the fix is trivial and safe.
   If you disagree with a comment, reply on the PR explaining why instead of "fixing" it blindly.

3. FIX → commit → push to the PR branch. Pushing a new head makes the bots re-review automatically.

4. RE-CHECK. If APPROVAL_CONDITION is met → STOP and report "ready to merge" (do NOT merge unless I told
   you to). If not met and you've done < MAX_ITERS rounds → wait for the new review, then loop.
   If you hit MAX_ITERS → STOP and summarize exactly what's still blocking and why.

RAILS: never force-push; never merge unless explicitly authorized; never resolve a reviewer's thread you
didn't actually address; if a comment asks for something risky/out-of-scope, STOP and ask me.
Append each round to docs/plans/LOOP-LOG.md.
```

---

## How to run it

**Claude Code** — paste it, then wrap in `/goal` ("keep going until {{APPROVAL_CONDITION}} or
MAX_ITERS") so it survives across turns. Or attach the **Monitor** tool to the PR's CI so it reacts the
moment a new review lands instead of polling.

**Codex** — paste it; it'll poll on its own. Use `/agent` to check on it.

**Headless** — point [`../runners/heartbeat.ps1`](../runners/heartbeat.ps1) at a check-prompt file
containing this prompt; set the interval to your bots' typical review latency (5–10 min).

## Guardrails
The classic failure here is a chatty bot (CodeRabbit) sending the loop down an **8-hour, 3M-token** hole
over nits — the exact horror story from the video. Keep `MAX_ITERS` low, triage hard, and read
[`../guardrails.md`](../guardrails.md).
