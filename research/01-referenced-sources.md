# Referenced sources — what Theo points at, and what each actually is

This is the enrichment layer behind [`00-source-video.md`](00-source-video.md): every person, tool,
and idea name-checked in the video, what it really is, the loop pattern it contributes, the concrete
mechanics, the pitfalls, and citations. The distilled, named patterns live in
[`02-pattern-catalog.md`](02-pattern-catalog.md); the runnable implementations live in
[`../toolkit/`](../toolkit/README.md).

> Research note: gathered June 2026 via web search + the video transcript. Confidence is flagged per
> source. Anything I could not pin to a resolving source is marked *(unverified)* rather than asserted.

---

## 1. The Ralph loop — Geoffrey Huntley  ·  confidence: high

**What it is.** The original brute-force agent loop. You put your instructions in a file (`PROMPT.md`
/ a PRD) and run the agent on it over and over in a shell loop:

```bash
while :; do cat PROMPT.md | your-agent-cli; done
```

Named after Ralph Wiggum (Simpsons) — "deterministically bad in an undeterministic world," cheerfully
ramming the same wall until it breaks. Huntley used it to build **CURSED**, a full programming language,
almost entirely autonomously over ~3 months.

**The key insight (why it works).** *Fresh context every iteration is the point, not a side effect.*
LLM quality measurably degrades as context fills (somewhere past ~100–150k tokens). By restarting clean
each loop, the agent never rots. State that must survive the reset lives **outside** the context window:

- the **codebase on disk** (the real source of truth),
- a **TODO / PRD / progress file** the agent reads and updates,
- **git history**.

**Loop pattern it contributes.** *Brute-force / stateless-iteration loop* — see
[`../toolkit/runners/ralph.ps1`](../toolkit/runners/ralph.ps1).

**Pitfalls (Theo's exact complaint).** "Massively increased the error rate." A dumb loop with no review
gate will happily compound mistakes. It needs prompt-file discipline (tight, self-correcting
instructions) and a verification step, or it drifts. Great for greenfield/grind work, risky on
delicate code.

**Sources:** https://ghuntley.com/ralph/ · https://github.com/snarktank/ralph · https://ralph-wiggum.ai/

---

## 2. "Loops, not prompts" + OpenClaw — Peter Steinberger (steipete)  ·  confidence: high

**What it is.** Steinberger is the person whose posts kicked off the 2026 "loop engineering" discourse.
The line Theo quotes:

> "Here's your monthly reminder that you shouldn't be prompting coding agents anymore. You should be
> designing loops that prompt your agents."

And the concrete one that actually converted Theo:

> "Tell Codex to maintain your repos. Wake up every 5 minutes and direct work to threads. That makes it
> easy to parallelize + steer work as needed." — combined with an *orchestrator skill* plus triaging,
> auto-review, and computer-use skills so some work lands autonomously.

**"The open claw chaos."** This is **OpenClaw**, Steinberger's always-on general orchestrator: a
persistent **heartbeat** that calls an agent on a fixed cycle, backed by a durable state DB and
crash-recovery. It's the reference implementation of the heartbeat-orchestrator idea.

**Loop pattern it contributes.** *Heartbeat / poll-and-direct orchestrator* — a long-lived controller
that wakes on a timer, reads state, and dispatches work to worker threads. See
[`../toolkit/runners/heartbeat.ps1`](../toolkit/runners/heartbeat.ps1) and the orchestrator prompt.

**Pitfalls.** A persistent orchestrator with money attached is exactly where runaway token burn happens;
needs hard caps and kill conditions.

**Sources:** https://x.com/steipete/status/2063697162748260627 · https://github.com/steipete

---

## 3. Recursive self-improvement essay — Anthropic  ·  confidence: medium

**What it is.** An Anthropic (Anthropic Institute) essay from June 2026, "When AI builds itself,"
co-authored by Jack Clark / Marina Favaro. Theo uses it for its framing of how the human↔AI **work loop**
has evolved, not for the AGI-policy argument.

**The loop evolution it describes (Theo's paraphrase):**
1. Person uses a computer → eventually builds a chatbot / model.
2. Person asks the chatbot questions, **copy-pastes** answers into code. ("coding is copy-paste")
3. IDEs/terminals let the model **edit code directly** — no more copy-paste.
4. **Workflows & sub-agents** — the model breaks up and dispatches its own work.
5. **Closing the loop** — the model audits its own output and re-runs again and again.

**Important caveat (theirs and Theo's).** We are explicitly *not* at autonomous recursive
self-improvement; this is a direction, not a present reality. Theo echoes this: he is not at the
"write the loop and walk away from prod" point.

**Loop pattern it contributes.** The *conceptual ladder* the whole toolkit climbs — each rung removes a
human copy-paste / handoff step.

**Sources:** Anthropic essay "When AI builds itself" (June 2026) · coverage:
https://www.scientificamerican.com/article/anthropic-warns-ai-may-soon-begin-recursive-self-improvement/
· https://www.axios.com/2026/06/04/anthropic-warns-ai-build-successors

---

## 4. The HTML-plan pattern — credited to "Thoric"  ·  confidence: medium

**What it is.** Instead of having the agent write its implementation plan as a markdown file, have it
write a **self-contained, responsive `<topic>-plan.html` file**. Theo: "it is so much easier to see what
my agents want to do and read it in a way that I can even open on my phone." He credits "Thoric" for
introducing him to it; the broader pattern is well established (e.g. the `html-spec-planning` skill in
`f-labs-io/agent-html-skills`).

**Why HTML over markdown for plan review.**
- Renders richly **anywhere** without a markdown viewer — including a phone browser.
- Collapsible sections, checkboxes, color-coded risk, internal anchors → skimmable.
- It's an **artifact**: a file you open, share a link to, and keep, not a chat blob you scroll past.

**Loop pattern it contributes.** *Plan-then-spawn* — the human-readable gate between "agent proposes" and
"agent executes." See [`../toolkit/prompts/04-html-plan.md`](../toolkit/prompts/04-html-plan.md).

**Pitfalls.** Don't let pretty HTML substitute for a *machine-actionable* plan — the plan file the
implementer agent consumes should still have explicit tasks/IDs.

**Sources:** https://github.com/f-labs-io/agent-html-skills · https://addyosmani.com/blog/good-spec/

---

## 5. Codex CLI primitives — OpenAI  ·  confidence: high

**What it is.** Theo's "stock Codex" runs the headline experiment. The relevant primitives:

- **First-class subagents / threads:** one Codex thread can spawn another. This is the "a thread in
  Codex could spin up another thread" realization that unlocked Theo. You ask in natural language, e.g.
  *"Review this branch with parallel subagents: one for security, one for test gaps, one for
  maintainability; wait for all three, then summarize with file references."* Codex handles spawning,
  waiting, routing follow-ups, and consolidating.
- **`/agent`** to switch between / inspect / steer / stop running threads.
- **Custom agents** under `.codex/agents/` or `~/.codex/agents/`.
- **Limits** via `[agents]` config: `agents.max_threads`, `agents.max_depth`,
  `agents.job_max_runtime_seconds` — your built-in cost/safety rails.
- **Goal-first threads** are persisted and returned by thread list/search.
- **Headless:** `codex exec "<prompt>"` for non-interactive / scripted runs.

**Loop pattern it contributes.** *Dynamic sub-loop orchestration* (thread spawns thread) +
*linear goal threads*.

**Sources:** https://developers.openai.com/codex/subagents · https://developers.openai.com/codex/cli ·
https://developers.openai.com/codex/changelog

---

## 6. Claude Code primitives — Anthropic  ·  confidence: high

**What it is.** Same loop primitives, Anthropic's harness (this is also the harness you're reading this in):

- **`/goal`** (shipped ~v2.1.139, May 2026): a native loop that runs **across turns until a condition you
  wrote is true**, with a separate fast model grading the work after every turn ("did you finish? if no,
  keep going"). This is the *linear self-checking loop* primitive.
- **`/loop`**: run a prompt/command on a recurring interval (scheduled tasks).
- **Built-in git worktrees** (`claude --worktree`, ~v2.1.49): each session/subagent gets its own branch +
  files, zero cross-contamination, auto-naming + auto-cleanup. This is Theo's "isolated worktree per PR."
- **Background subagents** (~v2.0.60): kick off a research/impl subagent that returns when done while you
  keep working — the `Agent`/Task tool. Subagent isolation pairs with worktrees.
- **Monitor / background-watcher tool:** spawns a watcher and streams its events into the conversation —
  "babysit a PR's CI," "tail a run," react the moment something happens. No `sleep` loop needed.
- **Headless mode** (`claude -p "<prompt>"`): one-shot, no TTY — what makes overnight / remote / CI /
  cross-machine runs possible.

**Loop pattern it contributes.** Everything: sub-loops (subagents+worktrees), linear loop (`/goal`),
heartbeat (`/loop` + Monitor), and the dynamic orchestrator built on top.

**Sources:** https://code.claude.com/docs/en/whats-new/2026-w15 · https://code.claude.com/docs

---

## 7. AI PR-review bots — CodeRabbit · Greptile · Macroscope  ·  confidence: high

**What they are.** GitHub apps / Actions that auto-review every PR and leave comments like a reviewer.
Theo's loops *consume their output* instead of him copy-pasting it.

| Bot | Character | Note |
|---|---|---|
| **CodeRabbit** | Most "talkative" — bugs + style + nits; 2M+ repos | broad coverage, more noise |
| **Greptile** | Reviews with **whole-repo context** (indexes the codebase) | Theo's "reptile" (auto-caption) |
| **Macroscope** | High precision (~98% on v3) — nearly every comment is a real bug | low noise |

**How an agent reads + acts on their comments (the load-bearing mechanic for the PR-watch loop):**

```bash
gh pr view  <PR> --repo <owner/repo> --comments          # human + bot comments
gh api repos/<owner>/<repo>/pulls/<PR>/comments           # inline review comments (JSON)
gh pr checks <PR> --repo <owner/repo>                      # CI / bot check status
gh pr view  <PR> --repo <owner/repo> --json reviews       # approval states
```

The agent polls these, addresses each actionable comment, pushes, and the bots **re-review the new SHA
head** automatically — that's the loop.

**Pitfalls.** Talkative bots (CodeRabbit) generate nits that can send a loop down an 8-hour / 3M-token
rabbit hole over trivia (Theo's real horror story). Filter to actionable/severity, and cap iterations.

**Sources:** https://coderabbit.ai · https://www.greptile.com · https://macroscope.com

---

## 8. Theo's context — projects, claims, economics  ·  confidence: high

- **Prior video** "things I like about Claude Code" — where he warmed to workflows & sub-agents (the
  step before this video).
- **"The loop people were right"** — his public concession to the steipete camp.
- **Boris Cherny** — cited as claiming *fully autonomous* loops (write the loop, code happens with no
  oversight). Theo calls that "stupid" for real prod with millions of users — *for now*.
- **His projects in the demo:** **Lakebed** (the isolate layer he was rebuilding — the 4-stacked-PR job),
  **Hermes agent** (the context-fetching agent he had a 12h+ `/goal` rewriting in Rust), **T3 Chat**,
  **T3 Code** (his own harness; he notes he ran this on *stock* Codex, not T3 Code).
- **Economics (the part people miss):** loops only pencil out on **flat-rate subscription plans**, not
  API pricing. On the **$200 plan** all this looping left him at ~29% of his weekly limit; he frames
  unused limit as wasted money ("treat the limit like a challenge"). ~$10k of inference *value* in June
  across three $200 plans (~$600 spend). One loop burned **3M+ tokens / 8 hours to fix three small
  comments** — the cautionary tale.

**Sources:** https://www.youtube.com/watch?v=iJVJwmCKW9o · https://t3.gg · https://x.com/theo

---

## Consolidated source list

- Ralph loop — https://ghuntley.com/ralph/ · https://github.com/snarktank/ralph · https://ralph-wiggum.ai/
- steipete / OpenClaw — https://x.com/steipete/status/2063697162748260627 · https://github.com/steipete
- Anthropic RSI essay — https://www.scientificamerican.com/article/anthropic-warns-ai-may-soon-begin-recursive-self-improvement/ · https://www.axios.com/2026/06/04/anthropic-warns-ai-build-successors
- HTML plan — https://github.com/f-labs-io/agent-html-skills · https://addyosmani.com/blog/good-spec/
- Codex — https://developers.openai.com/codex/subagents · https://developers.openai.com/codex/cli · https://developers.openai.com/codex/changelog
- Claude Code — https://code.claude.com/docs/en/whats-new/2026-w15 · https://code.claude.com/docs
- Review bots — https://coderabbit.ai · https://www.greptile.com · https://macroscope.com
- Theo — https://www.youtube.com/watch?v=iJVJwmCKW9o · https://t3.gg · https://x.com/theo
