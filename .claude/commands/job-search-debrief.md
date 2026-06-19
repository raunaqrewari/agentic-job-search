---
description: Debrief a real (LIVE) interview — saves the transcript, gets a BLIND grade, records a predicted-vs-actual calibration row, then runs interview-capture in LIVE mode to propagate what surfaced. Propose-only; one diff.
argument-hint: "\"<Company> / <Round>\" [path-to-transcript]"
---

Execute the skill module at `.claude/skill-modules/job-search-debrief.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Honor every invariant in the module — especially: the blind grader sees only the Q&A + role
context (never prep files, never our own read), a real interview never flips a coverage row,
and nothing canonical is written without the user's confirm (propose-only, one diff).

Arguments passed by the user: $ARGUMENTS
