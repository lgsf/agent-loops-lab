# 04 · The HTML plan

> Pattern **P6**. Credited in the video to "Thoric." Instead of a markdown plan you skim in the terminal,
> have the agent emit a **self-contained, phone-readable HTML plan** you can open anywhere. It's the cheap,
> early intervention point before a loop spends real money — *"look at the plan, not the code-too-early."*

## What it does
Makes the agent write its implementation plan as `docs/plans/<topic>-plan.html`: a single file, no build
step, responsive, with per-task checkboxes, rationale, risks, and the file list it intends to touch.

## When to use it
Before **any** non-trivial multi-step run, and as PHASE 0 of the [orchestrator](01-orchestrator.md). The
HTML plan is what you review on your phone while the loop does the work.

## Why HTML over markdown (for *human plan review*)
- Opens richly in any browser — including your phone — with **zero** tooling.
- Collapsible sections, checkboxes, and color-coded risk make a long plan **skimmable**.
- It's a durable **artifact** (open it, share a link, keep it), not a chat blob you scroll past.
- Caveat: the plan the *implementer* consumes still needs explicit, atomic tasks with IDs — pretty ≠
  actionable. Keep both: readable for you, structured for the agent.

---

## The prompt

```text
Before implementing, write your plan as a SINGLE self-contained HTML file at:
  docs/plans/{{TOPIC_SLUG}}-plan.html

Requirements:
- One file, no external CSS/JS/CDN — inline everything so it opens offline and on a phone.
- Responsive (readable on a 375px-wide screen). Use system fonts; generous line-height; max-width ~820px.
- Structure:
    • Title + one-sentence goal.
    • "Why / context" (2–4 sentences).
    • "Approach" (the chosen design, briefly justified).
    • "Tasks" — a checklist (<input type=checkbox>) of atomic steps, each with a stable id like TASK-01
      and the file(s) it touches.
    • "Files to change" — a table of path → what changes.
    • "Risks & unknowns" — color-coded (green/amber/red) with a one-line mitigation each.
    • "Open questions for the human" — anything you need me to decide.
- Keep the prose tight. The plan should fit on a phone screen per section.
Then STOP and give me the file path. Do not start coding until I reply.
```

## Minimal template the agent can start from

```html
<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{TOPIC}} — plan</title>
<style>
  :root{--bg:#0f1115;--fg:#e6e6e6;--mut:#9aa4b2;--card:#171a21;--red:#ff6b6b;--amber:#ffd166;--green:#06d6a0}
  *{box-sizing:border-box} body{margin:0;background:var(--bg);color:var(--fg);
    font:16px/1.6 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
  main{max-width:820px;margin:0 auto;padding:20px}
  h1{font-size:1.5rem;margin:.2em 0} h2{font-size:1.1rem;margin:1.4em 0 .4em;color:var(--mut)}
  section{background:var(--card);border-radius:12px;padding:14px 16px;margin:12px 0}
  li{margin:.3em 0} table{width:100%;border-collapse:collapse} td,th{padding:6px;border-bottom:1px solid #2a2f3a;text-align:left}
  .r{color:var(--red)}.a{color:var(--amber)}.g{color:var(--green)}
  code{background:#0008;padding:1px 5px;border-radius:5px}
</style>
<main>
  <h1>{{TOPIC}}</h1>
  <p><strong>Goal:</strong> {{ONE_SENTENCE_GOAL}}</p>
  <section><h2>Why</h2><p>…</p></section>
  <section><h2>Approach</h2><p>…</p></section>
  <section><h2>Tasks</h2>
    <ul style="list-style:none;padding:0">
      <li><label><input type="checkbox"> <strong>TASK-01</strong> … <code>path/to/file</code></label></li>
    </ul>
  </section>
  <section><h2>Files to change</h2>
    <table><tr><th>Path</th><th>Change</th></tr><tr><td><code>…</code></td><td>…</td></tr></table>
  </section>
  <section><h2>Risks &amp; unknowns</h2>
    <ul><li><span class="a">●</span> … — <em>mitigation:</em> …</li></ul>
  </section>
  <section><h2>Open questions</h2><ul><li>…</li></ul></section>
</main></html>
```

## How to run it
Drop the prompt in front of any task ("…but first, write the plan as HTML per
toolkit/prompts/04-html-plan.md"). Open the file with `start docs/plans/<topic>-plan.html` (Windows) or
just double-click it. The [orchestrator](01-orchestrator.md) calls this automatically in PHASE 0.

## Guardrails
The HTML plan is your **early, cheap** checkpoint — use it. Approving a plan on your phone costs nothing;
discovering the loop went the wrong way after 3M tokens does. See [`../guardrails.md`](../guardrails.md).
