---
description: Generate per-round interview prep for a role (JD + company research + STAR matches + questions)
argument-hint: "\"Company / Role\" [--round screen|onsite|hm|product|exec|behavioral] [--no-chrome]"
---

Execute the skill module at `.claude/skill-modules/job-search-prep.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Arguments passed by the user: $ARGUMENTS
