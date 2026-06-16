---
description: Headless discovery sweep (Gmail + web + ATS) → ranked queue + daily apply slate
argument-hint: "[--headless] [--no-draft] [--max-draft=N]"
---

Execute the skill module at `.claude/skill-modules/job-search-source.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Arguments passed by the user: $ARGUMENTS
