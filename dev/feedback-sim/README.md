# Virtual customer feedback session (`feedback-sim`)

A repeatable way to **test the product the way a real user would experience it** — without a real user. You define a synthetic customer (a fictional persona with a rich, consistent backstory), drive them through the entire loop on an isolated sandbox, have the `qa` agent verify the contracts AND score the experience as that customer, and get a per-stage token report.

> This is **dev/QA tooling**, not part of the product a job-seeker runs. It's shipped build-in-the-open so contributors can see how the loop is validated. Nothing here contains real personal data — the persona is fictional by construction.

## Why it exists
The loop is LLM-driven end-to-end (`discover → rank → tailor → track → prep → iterate`); unit tests can't tell you whether it *feels* right or whether evidence actually propagates. A synthetic customer can: it exercises every handoff, surfaces UX friction in the customer's own voice, and gives a regression baseline.

## When to run it
- Before merging any change to the loop modules or the interview system.
- After a refactor, as a regression check (compare feedback-surface scores + findings against the last run in `runs/`).
- When you change onboarding, the Judge, or capture — the highest-leverage surfaces.

## How to run it
1. **Persona** — copy `persona-template.md`, fill it for the customer you want to test (anchor on a public sample resume; invent rich, consistent stories + honesty bounds). Keep them fictional.
2. **Harness** — follow `harness.md` step by step: clone the repo to a `/tmp` sandbox, `setup.sh` with the persona's identity, then run each loop stage as a **spawned agent** (sonnet overrides for economy) with the persona consulted for inputs.
3. **Verify + feedback** — spawn the `qa` agent to verify the contracts on the sandbox and score the **feedback surfaces** in `feedback-surfaces.md` (F1–F6), in the customer's voice.
4. **Record** — drop a dated summary in `runs/` (persona + findings + surface scores + the per-stage token table). Tear down the sandbox.

## What you get
- **Correctness**: did the contracts hold (Judge ran, tracking model, blind boundary, capture propagation, no `||`)?
- **Experience**: F1–F6 scores + 1–2 lines of feedback per surface, in the persona's voice.
- **Cost**: a per-stage token table (every stage is a spawned agent → `subagent_tokens` per call).

## Shape borrowed from
a sibling project's eval pattern: persona-in-context + a QA agent that walks user journeys + a small versioned rubric, with the automated runner deferred. See `harness.md` for the cast and the token-economy levers proven in the first run (`runs/2026-06-19-john-ai-pm.md`).
