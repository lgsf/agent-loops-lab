# agent-loops-lab

Research + a runnable toolkit for **"loop engineering"** — designing loops that prompt your coding
agents (and let agents orchestrate other agents), distilled from Theo's video
**["I guess we're writing loops now?"](https://www.youtube.com/watch?v=iJVJwmCKW9o)** (t3.gg, June 2026)
and the sources it points at.

> **The one big idea:** stop hand-prompting agents one step at a time. Design loops that prompt your
> agents, and **automate the work you normally do *after* the agent finishes** — running, verifying,
> committing, opening PRs, addressing review comments, re-reviewing. The headline result in the video: a
> single request produced **a loop that dynamically spun up sub-loops** and filed, reviewed, and merged
> **four stacked PRs overnight** with zero human keystrokes in between.

Built so you can **test it on personal projects you can't finish on your own.**

## Folder map
```
agent-loops-lab/
├── README.md            ← you are here
├── EXAMPLES.md          ← end-to-end walkthrough on a stuck side project (start here to try it)
├── research/            ← the homework
│   ├── 00-source-video.md        full breakdown of the Theo video (thesis, story, quotes)
│   ├── 01-referenced-sources.md  every person/tool he references, what it is, citations
│   └── 02-pattern-catalog.md     the 8 named loop patterns, distilled + compared
└── toolkit/             ← our own version (the part you run)
    ├── README.md                 mental model + "which one do I use when?" table
    ├── guardrails.md             cost economics + the hard safety checklist
    ├── prompts/                  6 paste-ready prompts (01 orchestrator … 06 prompt-yourself-out)
    └── runners/                  ralph + heartbeat loop engines (PowerShell + bash)
```

## 60-second quickstart
1. Read [`toolkit/guardrails.md`](toolkit/guardrails.md) (cost + safety — genuinely read it).
2. Pick a **side project on a subscription-plan account**, in a fresh `git worktree`.
3. Easiest first win: open [`toolkit/prompts/06-prompt-yourself-out.md`](toolkit/prompts/06-prompt-yourself-out.md)
   and hand off **one** step you currently do by hand.
4. Ready for the real thing: use [`toolkit/prompts/01-orchestrator.md`](toolkit/prompts/01-orchestrator.md)
   on a multi-PR goal, review the HTML plan on your phone, and let it loop.
5. Full walkthrough with commands: [`EXAMPLES.md`](EXAMPLES.md).

## What this is / isn't
- **Is:** a lean, opinionated starting kit — paste-ready prompts + two small loop runners + the research
  behind them. Faithful to the video's minimalism (almost no custom skills/plugins).
- **Isn't:** a framework, or an endorsement of fully-autonomous, no-oversight loops on production. Keep a
  human merge gate; see [`toolkit/guardrails.md`](toolkit/guardrails.md).

## Credits / sources
Distilled from the video + Geoffrey Huntley (Ralph), Peter Steinberger/OpenClaw, Anthropic's
recursive-self-improvement essay, the HTML-plan pattern, Codex & Claude Code primitives, and the
CodeRabbit/Greptile/Macroscope review bots. Full citations in
[`research/01-referenced-sources.md`](research/01-referenced-sources.md).

## Remote
Local-only for now. A git remote will be added later — `git init && git add . && git commit` whenever
you're ready (a [`.gitignore`](.gitignore) is included; loop logs and secrets are excluded).
