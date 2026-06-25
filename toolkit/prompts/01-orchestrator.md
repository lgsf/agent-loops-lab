# 01 · The dynamic stacked-PR orchestrator ⭐

> The centerpiece. Pattern **P5** in [the catalog](../../research/02-pattern-catalog.md). This is the prompt
> that reproduces the video's headline result: *"I asked the model if I could make this loop and it made a
> loop that makes sub-loops dynamically."* Four stacked PRs filed, reviewed, and merged overnight.

## What it does
You hand the agent **one goal that's too big for a single PR**. The agent decides the breakdown itself
(stacked vs parallel), writes a human-readable plan, then builds and runs a **dynamic workflow**: for each
piece it spawns an implementation thread (in an isolated worktree), files a PR, spawns a review thread,
loops until the PR is approved, passes a **merge gate**, then triggers the next piece.

## When to use it
A multi-part feature/refactor with internal ordering — the kind of thing you'd normally babysit across a
weekend. **Not** for a one-line fix (use the agent directly) and **not** for prod systems with many users
(see [guardrails](../guardrails.md)).

## Prerequisites
- A coding harness that can spawn sub-threads/sub-agents: **Claude Code** (subagents + `claude --worktree`)
  or **Codex** (`.codex/agents`, thread-spawns-thread).
- `git` + `gh` authenticated for the repo. A review bot on the repo helps (CodeRabbit / Greptile /
  Macroscope) but is optional — the agent can self-review with a second thread.
- You're on a **subscription plan**, not API pricing ([why](../guardrails.md)).

---

## The prompt

```text
GOAL: {{GOAL}}
REPO: {{REPO}}            # owner/name; work happens on branches off the default branch
REVIEW_CMD: {{REVIEW_CMD}}   # how a fresh thread reviews a PR, e.g. "codex exec 'review PR #N for correctness, security, and test gaps'" — or "rely on the CodeRabbit/Greptile bot comments"
MERGE_POLICY: {{MERGE_POLICY}}   # "human-approves" (default) | "auto-if-green-and-approved"
POLL_MINUTES: {{POLL_MINUTES}}   # heartbeat interval, e.g. 7
MAX_PRS: {{MAX_PRS}}             # hard cap on PRs you'll let this create, e.g. 5

Do NOT start coding yet. Work in these phases and stop for my OK only where I say STOP.

PHASE 0 — SCOPE & BREAKDOWN (you decide, don't ask me how to split it)
1. Investigate the repo enough to understand the goal.
2. Decide whether this is one PR or several. If several: how many, what each contains, and whether they
   must be STACKED (each builds on the last) or can run in PARALLEL. Justify briefly.
3. Respect MAX_PRS. If the goal genuinely needs more, say so and STOP for my decision.
4. For each PR, write an HTML plan file named docs/plans/<nn>-<slug>-plan.html
   (follow the conventions in toolkit/prompts/04-html-plan.md: responsive, phone-readable,
   per-task checkboxes, rationale, risks, file list). 
   >>> STOP here and tell me the plan filenames so I can skim them. <<<

PHASE 1 — BUILD THE WORKFLOW (after my OK)
Design a workflow/orchestrator (a script, a /goal thread, or a sub-agent plan — your choice) that, for
each piece in order, does the following. Each piece runs in its OWN isolated git worktree so nothing
blocks my main tree:
  a. IMPLEMENT: spawn a fresh thread to implement the piece per its HTML plan. Commit on a branch
     named loop/<nn>-<slug>.
  b. VERIFY before review: run the build + tests + (if a UI) start the dev server and check the change
     actually works. If verification fails, fix and re-verify before filing the PR. Never file a red PR.
  c. FILE PR: push the branch and open a PR against the appropriate base
     (the previous PR's branch if stacked, else the default branch). Title + body summarize the plan.
  d. REVIEW LOOP: spawn a separate review thread (via REVIEW_CMD) and/or read the review-bot comments
     with:  gh pr view <N> --repo {{REPO}} --comments  and  gh api repos/{{REPO}}/pulls/<N>/comments
     Address every ACTIONABLE comment (ignore pure nits/style unless trivial), push fixes, and let the
     bots re-review the new head. Repeat until: approvals are in AND there are no unresolved actionable
     comments, OR you hit 6 review rounds (then STOP and summarize what's blocking).
  e. MERGE GATE:
       - if MERGE_POLICY = human-approves: STOP and ask me to merge.
       - if MERGE_POLICY = auto-if-green-and-approved: merge only if CI is green AND there is at least
         one approval AND no unresolved actionable comments. Otherwise STOP and ask.
  f. ADVANCE: after merge, pull the latest default branch, then start the next piece's worktree.

HEARTBEAT: drive the loop by waking every {{POLL_MINUTES}} minutes: read the status of the active
implementation thread, detect newly-filed PRs (new SHA heads), spawn review threads, send findings back,
re-review after fixes, and only create the next worktree after the current PR is merged.

HARD RAILS (never violate, even to "make progress"):
  - Never force-push, never push to the default branch directly, never close/merge a PR I didn't gate
    (unless MERGE_POLICY allows it under the exact conditions above).
  - Never touch files outside what the current piece's plan lists, except its own worktree's metadata.
  - Stop and ask me if: tests can't be made to pass after 3 tries, a migration/secret/infra change is
    needed, you'd exceed MAX_PRS, or anything looks destructive or irreversible.
  - Write a running log to docs/plans/LOOP-LOG.md (timestamp, piece, action, PR#, result) so I can see
    what happened while I was away.

Start with PHASE 0.
```

---

## How to run it

**Claude Code**
1. Open the repo in Claude Code. Optionally start the orchestrator in its own worktree: `claude --worktree`.
2. Paste the prompt (filled in). Skim the HTML plans it produces, reply "OK".
3. To make the loop self-driving across turns, wrap PHASE 1 in `/goal` ("keep going until all
   {{MAX_PRS}} pieces are merged or you're blocked"), and/or let it use background subagents per piece.
4. Walk away. Check `docs/plans/LOOP-LOG.md` and your PR list when you're back.

**Codex**
1. `codex` in the repo. Paste the prompt. Codex spawns sub-threads itself; cap them in `~/.codex/agents`
   with `agents.max_threads` / `agents.max_depth` / `agents.job_max_runtime_seconds`.
2. Use `/agent` to inspect, steer, or stop any running thread.

**Headless / overnight / spare machine**
- Drive the heartbeat with [`../runners/heartbeat.ps1`](../runners/heartbeat.ps1) (or `.sh`), whose check
  prompt is "advance the orchestrator one step per the workflow in docs/plans/". See
  [EXAMPLES.md](../../EXAMPLES.md).

## Guardrails
This prompt can spend a lot of money and file real PRs. Read [`../guardrails.md`](../guardrails.md) before
the first overnight run — especially the cost caps, the human merge gate, and the kill conditions.
