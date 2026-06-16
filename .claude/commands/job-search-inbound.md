---
description: Mine recruiter emails / LinkedIn DMs / profile views / invitations → leads + drafted replies
argument-hint: "[--channel=email|dms|viewers|invitations]"
---

Execute the skill module at `.claude/skill-modules/job-search-inbound.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

This command is interactive only — it requires your logged-in Chrome + Gmail. If `$ARGUMENTS`
contains `--headless`, fail fast as the module specifies.

Arguments passed by the user: $ARGUMENTS
