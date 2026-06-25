# Examples — applying the toolkit to a stuck side project

Two worked examples: a full **dynamic orchestrator** run (the video's headline pattern), and a quick
**Ralph** run. Both assume a personal repo on a **subscription-plan** agent account, and that you've
skimmed [`toolkit/guardrails.md`](toolkit/guardrails.md).

> Scenario: you have a half-finished side project — say `me/snippet-vault`, a little code-snippet
> manager — that's been stuck for months. There's real work left: search, tags, export, and a settings
> page. Too much for one sitting; perfect for a loop.

---

## Example A — the dynamic stacked-PR orchestrator (overnight)

### 1. Isolate the work
```powershell
# from the repo
git worktree add ../snippet-vault-loop -b loop/finish-features
cd ../snippet-vault-loop
# (or just: claude --worktree, which manages this for you)
```

### 2. Fill in and run the orchestrator prompt
Open [`toolkit/prompts/01-orchestrator.md`](toolkit/prompts/01-orchestrator.md), fill the placeholders:
```text
GOAL: Finish the four remaining features — full-text search, tagging, export to JSON/MD, and a settings page.
REPO: me/snippet-vault
REVIEW_CMD: rely on the CodeRabbit bot comments, plus spawn a fresh thread to review each PR for correctness and test gaps
MERGE_POLICY: human-approves
POLL_MINUTES: 7
MAX_PRS: 4
```
Paste it into Claude Code (or Codex) opened in the worktree. It will investigate, decide the breakdown
(likely: search → tags → export → settings, mostly parallel with settings last), and write an HTML plan
per piece, then **stop**.

### 3. Review the plans on your phone
```powershell
start docs/plans/01-search-plan.html      # opens in your browser; readable on mobile too
```
Skim each plan's tasks/risks. If good, reply **"OK"**. (This is your cheap, early intervention point —
see [04-html-plan.md](toolkit/prompts/04-html-plan.md).)

### 4. Let it loop
- **Interactive:** wrap PHASE 1 in `/goal` — *"keep going until all 4 pieces are merged or you're
  blocked"* — and walk away. It implements each piece in its own worktree, files a PR, spawns a review
  thread, addresses CodeRabbit/Greptile comments until clean ([02](toolkit/prompts/02-pr-watch-loop.md)),
  then **stops at the merge gate** for your approval before advancing.
- **Headless / overnight / spare machine:** write a one-line `CHECK.md` —
  *"Advance the orchestrator one step per the workflow in docs/plans/. Respect the HARD RAILS."* — and
  drive it with the heartbeat runner:
  ```powershell
  ../agent-loops-lab/toolkit/runners/heartbeat.ps1 -CheckPromptFile CHECK.md -IntervalMinutes 7 -MaxWakeups 80
  ```

### 5. Morning
Check your PR list and `docs/plans/LOOP-LOG.md`. Approve the PRs that look good (the merge gate held them
for you). Optionally run [05-morning-triage.md](toolkit/prompts/05-morning-triage.md) to get a one-screen
"merge these / stuck on these" digest. You did ~5 minutes of review; the loop did the rest.

### If something's off
`New-Item .loop-done` (or Ctrl-C) stops it. The damage, if any, is confined to the worktree — your main
branch never moved. Inspect `toolkit/runners/logs/` and the loop log.

---

## Example B — a quick Ralph run (one focused grind)

For a single bounded task — say *"get the test suite from 60% to 90% coverage"* — you don't need the
orchestrator. Use the [Ralph runner](toolkit/runners/ralph.ps1) + a goal-loop prompt.

### 1. Write `PROMPT.md` (the same text every iteration)
```text
Raise test coverage of src/ to >= 90% line coverage. Work in small commits.
Each run: read coverage/summary.json, pick the lowest-covered file, add meaningful tests for it,
run the suite, and update progress in TODO-coverage.md.
DONE_CONDITION: `npm test -- --coverage` reports >= 90% lines.
At the end of EVERY response: run the coverage check and paste the real number. If >= 90%, create the
file .loop-done and print GOAL_COMPLETE. Otherwise state the next file you'll tackle.
Never delete tests to game coverage. Stay within src/ and its test files.
```

### 2. Run it (bounded)
```powershell
./toolkit/runners/ralph.ps1 -PromptFile PROMPT.md -MaxIters 20
```
Fresh context each iteration (so it never context-rots); state lives in `TODO-coverage.md` + git. It
stops when coverage hits 90% (`.loop-done` / `GOAL_COMPLETE`) or after 20 iterations.

### 3. Review
Skim the diff and the commits. Coverage gaming is the classic Ralph failure mode — the prompt forbids it,
but verify.

---

## Picking the right tool (cheat sheet)
- One manual step bugging you → [06 prompt-yourself-out](toolkit/prompts/06-prompt-yourself-out.md)
- One thing to finish → [03 goal loop](toolkit/prompts/03-goal-loop.md) or [Ralph](toolkit/runners/ralph.ps1)
- One PR to get approved → [02 pr-watch](toolkit/prompts/02-pr-watch-loop.md)
- A multi-PR project → [01 orchestrator](toolkit/prompts/01-orchestrator.md)
- Staying informed → [05 morning triage](toolkit/prompts/05-morning-triage.md)

Always: isolate in a worktree, keep the human merge gate, bound the loop. [Guardrails](toolkit/guardrails.md).
