---
description: Interactive LinkedIn pull (Saved Jobs + search + learning signals) — needs logged-in Chrome
argument-hint: "[--no-save] [--no-search] [--no-boards] [--rank]"
---

Execute the skill module at `.claude/skill-modules/job-search-pull.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

This command is interactive and drives your logged-in Chrome over CDP at `:9222` — see the
module's Step 1 pre-flight.

Arguments passed by the user: $ARGUMENTS
