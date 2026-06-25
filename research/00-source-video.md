# Source video — "I guess we're writing loops now?"

> **Channel:** Theo – t3.gg · **Published:** 2026-06-18 · **Length:** ~24:44 (1484s)
> **URL:** https://www.youtube.com/watch?v=iJVJwmCKW9o
> Full auto-generated transcript of the video is bundled alongside this doc: [`source-transcript.txt`](source-transcript.txt).

This doc is the primary-source breakdown: the thesis, the narrative, every name/tool referenced,
the concrete patterns demonstrated, the economics, and the load-bearing quotes. The enrichment on
each referenced source lives in [`01-referenced-sources.md`](01-referenced-sources.md); the distilled,
reusable patterns live in [`02-pattern-catalog.md`](02-pattern-catalog.md).

---

## 1. The one-sentence thesis

> "You shouldn't be **prompting** coding agents anymore. You should be **designing loops that prompt your agents.**"

Theo is initially skeptical of this ("this memo didn't make it to me"), then converts after building
with loops himself. His refined position by the end:

- We should still write prompts.
- But **the majority of your agent runs should probably run on prompts you did not write** — prompts the
  agents generate for themselves.
- The real unlock is **automating the work you do *after* an agent finishes a task** (run it, verify it,
  commit, push, open a PR, gather review feedback, address it, re-review, merge, start the next piece).

## 2. The narrative arc (how he got converted)

1. **Skeptic phase.** He'd seen the **Ralph loop** — helped him think about agents doing more over time,
   but "massively increased the error rate." Cool, not productive. He kept going back to being the human
   in the loop: ask for a plan → read it → "looks good, do part 1, then 2, then 3" → have another agent
   review → carry feedback back to the first agent. **He was the one running the loop and doing the
   handholding / context-passing.**
2. **Pete ("steipete") is ahead of the curve.** Theo frames Pete as the experimental "duct-tape future"
   figure. Two of Pete's posts move him: (a) the "design loops that prompt your agents" thesis, and
   (b) the concrete one: *"Tell Codex to maintain your repos. Wake up every 5 minutes and direct work to
   threads… uses an orchestrator skill combined with triaging, auto-review, and computer-use skills so
   some work can land autonomously."* The click moment: **a Codex thread can spin up another Codex thread.**
3. **Recursive self-improvement framing.** He uses Anthropic's recursive-self-improvement article to chart
   how the work loop evolved: *person uses computer → builds chatbot → asks chatbot, copy/pastes answers
   into code → IDEs/terminals let the model edit code directly → workflows & sub-agents → **closing the loop**
   so the model audits its own work and re-runs it again and again.*
4. **He criticizes static personas.** Pre-defining "adversarial reviewer / security reviewer / explorer"
   persona skills in markdown "makes no sense" — it misses the point of agents: **they're dynamic** and can
   build the context and roles they need on the fly. (Analogy: a template where every file is pre-created and
   you just edit them is stupid.)
5. **First taste — the PR-watch loop.** On a big refactor, he let Opus break the work into sub-agents
   itself (didn't say how to split). Key move: **told the agent to monitor the PR for comments** from his
   review bots, instead of him copy-pasting those comments in. Set up on an **isolated worktree on another
   machine on his network** so it doesn't block other work. "It's been doing it now for 6+ hours… a ton of
   improvements."
6. **Agent-runs-agent.** He told Claude: "when you're done, run Codex with this command to get feedback,
   then address it." Worked well — removed him from the review copy-paste step.
7. **The headline event — the dynamic stacked-PR orchestrator.** Rebuilding the isolate layer in **Lakebed**.
   The model itself said the work was "at least three PRs," mostly **stacked** with some parallelism. He had
   it write **HTML plans** (the Thoric pattern) per piece, then sent the message that "impacted my psychosis
   the most":
   > "Would it be possible to make a workflow that (1) spins up a separate thread to make the PR, (2) spins up
   > another thread to review that PR when filed, (3) puts thread 1 in a loop reviewing comments until it gets
   > all approvals, then (4) merges the PR and triggers another one for the next piece?"
   The model designed a **heartbeat workflow** (poll every 5–10 min: read implementation-thread status, detect
   filed PRs, create a fresh review thread on each new SHA head, send actionable findings back, re-review after
   fixes, pull latest main before creating the next worktree). He said "make the workflow and use it to file the
   remaining PRs." **Sunday 2:29am → 6:50am: woke up to 4 stacked PRs, reviewed to hell and back, all merged.**
   > "I asked the model if I could make this loop and **it made a loop that makes sub-loops dynamically.**"

## 3. The deeper point — dynamic shape beats static shape

Theo's career analogy: traditional **agile/sprint** loops force work into a static waterfall-ish shape.
The most productive teams build a **custom shape around the problem**. Agents now let *the shape of the loop /
structure / workflow be dynamically generated to fit the shape of the work.* That dynamism — not the loop
mechanic itself — is the cool part.

He also uses the same loop thinking outside code: a **monitor-and-report loop** that watched 5G hotspot deals
and pinged him on Discord when Verizon dropped a new plan.

## 4. The "prompt yourself out of the loop" exercise (the actionable core)

> "Think about the work you do **before, during, and after** you prompt your agent. When your agent completes
> its task, pay attention to what you do next."

His own post-completion ritual, each step converted into "tell the agent to do that too":

| What he used to do by hand | What the agent should do instead |
|---|---|
| Run a dev server | Tell the agent to run it |
| Check if the work worked | Tell the agent to verify it (computer use is good now) |
| Commit | Tell the agent to commit once verified |
| Push + open a PR | Tell the agent to push and file the PR when ready |
| Copy-paste review-bot comments into the agent | Tell the agent to fetch + address them itself |
| Hop to Codex, ask "review this," copy result back | Tell the agent to spin up its own review threads |

> "The spicier way of putting this: **we are looking at the code too early.** If you're reading your agent's
> code before another agent reviewed it and gave feedback, you're wasting your own time."

Caveat he's explicit about: he is **not** at the fully-autonomous, no-oversight point (he calls that, as
claimed by some like Boris, "stupid" for real production code with millions of users — "at least not yet").
A human still gates the important merges.

## 5. Economics & guardrails (from the video)

- **Loops burn far more tokens.** A wrong path can run *longer* and cost more. One example: an 8-step Opus
  workflow ran **8 hours / 3M+ tokens** to address **three small review comments.** "Brutal. Absurd."
- **"If you're paying API prices, you probably shouldn't be doing loops yet."** The economics only work on
  flat-rate subscription plans.
- His actual usage: on the **$200 plan**, all this looping left him at **~29% of his weekly limit**. He frames
  unused limit as "thousands of dollars of inference you paid for and didn't use." June spend across machines
  ≈ **$10k of inference value** on three $200 plans (~$600 → ~$10k value).
- He uses **almost no custom skills/plugins** — "just stock Codex with a normal account." (Reinforces:
  the unlock is the loop mindset, not tooling.)
- **Safety rails he actually uses:** isolated **git worktrees** per PR ("I don't care about this directory,
  it's not blocking other work"), running loops on a **separate machine**, and a **human merge gate** on
  anything that matters.

## 6. Primitives & tools name-checked

| Name (as said) | What it actually is |
|---|---|
| **Ralph loop** | Geoffrey Huntley's brute-force `while true; do agent < prompt; done` technique |
| **Pete / steipete** | Peter Steinberger — "loops not prompts" philosophy; Codex heartbeat-orchestrator |
| **Anthropic recursive-self-improvement article** | Anthropic essay framing the evolving human↔AI work loop |
| **Thoric** | Introduced the **HTML plan** pattern (agent writes plans as HTML, readable on phone) |
| **Codex threads / `/goal`** | A Codex thread can spawn another thread; `/goal` keeps one thread looping until done |
| **Claude Code `/goal`, sub-agents, worktrees** | Same `/goal` linear-loop primitive; sub-agents; worktree isolation |
| **CodeRabbit / "reptile" (Greptile) / Macroscope** | AI PR-review bots that auto-comment on PRs |
| **Boris** | Boris Cherny — cited as claiming fully-autonomous no-oversight loops |
| **Lakebed / Hermes agent / T3 Chat / T3 Code** | Theo's own projects (the loops were run against these) |
| **Magic Patterns** | The video's sponsor (AI design tool) — *not relevant to the workflow* |

## 7. Distinct loop types he distinguishes

- **Dynamic workflow** (the star): the model creates **bespoke work + sub-loops** based on a pre-planned goal —
  e.g. the stacked-PR orchestrator that makes sub-loops per PR.
- **Linear `/goal` loop**: one thread plugging along on a single task, double-checking "am I done? if not,
  keep going," until complete. (He had one 12h+ goal rewriting Hermes agent in Rust.)
- **Heartbeat/poll loop**: wake every N minutes, read status, direct work / report.
- **Monitor-and-report loop**: watch external state (PRs, issues, deals) and notify you.

## 8. Load-bearing quotes

- "I asked the model if I could make this loop and **it made a loop that makes sub-loops dynamically.**"
- "We are **looking at the code too early.**"
- "Try to find where you have to be involved and see what it takes to **prompt yourself out of it.**"
- "Treat these [rate] limits like **challenges**… that's just money you're losing if you're not [using them]."
- "Loops are cool not because the technology or mindset is cool, but the idea of **letting agents do more is
  unbelievably powerful.** Ask your agent to do the next step and see if it impresses you."
