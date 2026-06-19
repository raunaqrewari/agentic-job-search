---
description: Run a live mock-interview session against the competency map. No-arg = director picks the highest-leverage competency; or pass an axis/competency. Spawns a BLIND interviewer, coaches your answer from real evidence, then runs interview-capture to harvest + propagate.
argument-hint: "[axis|competency e.g. \"3\" \"3.1 3.5\" \"behavioral\" \"product-sense\" \"analytics\" \"1.6\" | \"hm-fit for Company / Role\"]"
---

Execute the skill module at `.claude/skill-modules/mock-interview.md`.

Read that file in full **now** and follow it as your complete instructions for this run.
Resolve `${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` from `config.json` (Step 0) before anything
else; if `config.json` is missing, tell the user to run `./setup.sh` first and stop.

Honor every invariant in the module — especially: the interviewers stay BLIND (pass them no
prep-file contents, only the role context + the absolute interview-prep dir path), all
prep-file writing happens at close via `interview-capture`, and a coverage row is never
flipped ✅→❌.

Arguments passed by the user: $ARGUMENTS
