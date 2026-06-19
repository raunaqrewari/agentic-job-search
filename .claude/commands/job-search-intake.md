---
description: Onboarding on-ramp — ingest existing docs (old resumes, perf reviews, brag docs) into your evidence bank so the first draft has real material
argument-hint: "(drop docs in work-history/source-docs/ first)"
---

Execute the skill module at `.claude/skill-modules/job-search-intake.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Honesty bar: extract only what the documents actually state; flag gaps as `[NEED]`; never fabricate.

Arguments passed by the user: $ARGUMENTS
