---
description: Draft tailored resume + cover + contacts + outreach per role, with the un-skippable Judge gate
argument-hint: "[--starred] [--role \"Company / Role\"] [--top N] [--no-cover] [--no-chrome]"
---

Execute the skill module at `.claude/skill-modules/job-search-draft.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Honor every invariant in the module's "Contract" section — especially: no artifact set
without a tracker row, and no resume is done until the Judge (Step 3b.8) has run and its
scorecard appears in the per-role report.

Arguments passed by the user: $ARGUMENTS
