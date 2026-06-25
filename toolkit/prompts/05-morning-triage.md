# 05 · Morning triage / monitor-and-report

> Pattern **P7**. A loop whose output is *information for you*, not code. Theo uses this shape to start his
> day with "what PRs are worth merging vs forgetting," and even outside code — a loop that watched 5G
> hotspot deals and pinged him on Discord when Verizon dropped a new plan.

## What it does
On a schedule (or heartbeat), the agent scans some external state — open PRs/issues across your repos, a
CI dashboard, releases, prices — filters to what actually matters, and reports a short digest to a sink
you'll see (a Discord webhook, a file, an email draft).

## When to use it
You have several half-finished personal repos and want a daily "here's what's mergeable / what's stuck /
what needs you" without opening each one. Or you want to be notified about external changes without
babysitting a tab.

## Prerequisites
- `gh` authenticated (for the PR/issue variant).
- A report sink: a Discord/Slack **incoming webhook URL**, or just a markdown file you read.
- A scheduler: Claude Code **`/loop`**, the [heartbeat runner](../runners/heartbeat.ps1), or OS cron /
  Task Scheduler.

---

## The prompt

```text
REPOS: {{REPOS}}                 # e.g. "me/proj-a me/proj-b me/proj-c"
REPORT_SINK: {{REPORT_SINK}}     # a Discord webhook URL, or a file path like docs/triage/YYYY-MM-DD.md
FOCUS: {{FOCUS}}                 # what I care about, e.g. "PRs that are green+approved and just need a merge; issues labeled bug"

Produce a SHORT triage digest, then send it to REPORT_SINK. Steps:
1. For each repo in REPOS, gather:
     gh pr list   --repo <repo> --state open --json number,title,isDraft,reviewDecision,statusCheckRollup,updatedAt
     gh issue list --repo <repo> --state open --json number,title,labels,updatedAt
2. Classify PRs:
     ✅ MERGE NOW   — checks green AND approved AND not draft
     🔧 NEEDS WORK  — failing checks or unresolved review comments (one line on what's blocking)
     👀 NEEDS ME    — waiting on my decision/review
     💤 STALE       — no update in 14+ days → candidate to close
3. Pick the 3 issues that best match FOCUS.
4. Write a digest UNDER ~30 lines: a "Do these now" list, a "Stuck on" list, and a "Maybe drop" list.
   Be ruthless — the point is to save me time, not to list everything.
5. Send it:
     - if REPORT_SINK is a URL:  curl -H "Content-Type: application/json" -d '{"content":"<digest>"}' "REPORT_SINK"
     - if REPORT_SINK is a file: write/append the digest there.
Do NOT merge, close, or comment on anything. Report only.
```

---

## How to run it on a schedule

**Claude Code `/loop`**
```
/loop daily-at 08:00 "<paste the prompt above>"
```
(or `/loop 24h <prompt>`). The harness re-runs it on the interval.

**Heartbeat runner** — point [`../runners/heartbeat.ps1`](../runners/heartbeat.ps1) at a check-prompt file
containing the prompt, with a long interval (e.g. `-IntervalMinutes 720` for twice a day).

**OS scheduler (truly daily, machine on)** — Windows Task Scheduler / cron calling
`claude -p "$(cat morning-triage.txt)"`.

## Guardrails
Read-only by contract ("report only — do not merge/close/comment"). Even so, keep the run cheap (it's
mostly `gh` calls + a short summary) and rotate the webhook URL if the repo is public. See
[`../guardrails.md`](../guardrails.md).
