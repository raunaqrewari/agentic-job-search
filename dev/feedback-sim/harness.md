# Harness — running a feedback-sim session

The fixed script. Deterministic orchestration; the LLM work happens in spawned agents so each stage is **token-metered** (the Agent tool returns `subagent_tokens` per call).

## The cast
| Agent | Role | Model |
|---|---|---|
| **Persona** (e.g. "John") | The synthetic customer. Reads `persona-template.md`-derived brief; answers in-character; flags honestly when out of scope. | sonnet |
| **Operator** | Executes one loop stage by reading the shipped module + running it against the sandbox. | sonnet |
| **Interviewer** | Role-plays the shipped blind interviewer agent FILE (`.claude/agents/*-interviewer.md`) reading the sandbox bank. Stays blind. | sonnet (override the agent's `opus` default) |
| **QA** | Verifies contracts on the sandbox + scores F1–F6. | sonnet |
| **Main thread** | Orchestrates; for the mock stage spawns interviewer + persona per turn (one-level nesting → the orchestrator must be the main thread). | — |

## The script
0. **Sandbox + persona.** `git clone <repo> /tmp/<run>`; (optionally WebSearch one public sample resume to anchor structure); author the persona brief; `setup.sh` non-interactive with the persona's identity → sandbox data dirs; fill the persona's `seed.md` + `priorities.md` Current focus + `discovery.md` queries.
1. **Discover** (operator) → ranked `queue.md`. *(Bound the live sweep: ~4–5 queries, ≤6 JD fetches.)*
2. **Draft** (operator) on one role → `✎ DRAFTED` + Judge scorecard. *(pandoc may be absent → render degrades; that's a finding, not a stop.)*
3. **Track** (operator) `applied` → 9-col tracker row; queue row cleared.
4. **Prep** (operator) — optional; skip for economy and pick the mock competency directly.
5. **Mock** (main thread): spawn interviewer for Q1 → consult persona for A1 → re-spawn interviewer for a probe (**tell it NOT to re-read the bank** — big token saver) → persona A2 → interviewer closing calibration. Write the turn-log to `interview-prep/session-logs/`.
6. **Capture** (operator) on the turn-log → new chapter/story/coverage-flip/resume bullet/talking-point; first-real-capture cleanup of examples.
7. **QA** verify + feedback (qa agent) → contracts + F1–F6 scores + issues.
8. **Report + teardown** — assemble the per-stage token table; `rm -rf` the sandbox.

## Token-economy levers (proven in the first run)
- **`opus → sonnet` override** on interviewer + QA + persona + operator — the single biggest lever (interviewers default to opus). Pass `model: "sonnet"` at spawn.
- **"Don't re-read the bank" on probe turns** — cut a mock turn from ~37k → ~17k.
- **Skip the prep stage** when the mock target is obvious.
- **Bound discover** (few queries, few fetches) — the live web sweep is the variable cost.
- **Metering tax, accepted on purpose:** one spawn per stage costs more than a single combined operator, but buys the per-stage breakdown. For a cheap smoke test, combine stages into one operator and skip the table.
- Rough profile (first run, all sonnet): mock ≈ 30% of cost, QA ≈ 23%, draft/capture/discover mid-tier, track cheapest.

## Rules
- **Isolation:** everything in `/tmp/<run>`; never touch real data or the repo's tracked files.
- **No real person:** anchor on public samples; the persona is fictional.
- **Faithful blind boundary:** the interviewer reads only the bank + rubric, never `work-history/`/seed/persona.
- **Record before teardown:** save the run to `runs/`.
