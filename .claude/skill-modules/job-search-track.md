---
description: The track stage. Moves a role from queue (`✎ DRAFTED`) into applications/tracker.md when you apply, advances application status, and (optionally) runs an interactive Gmail confirmation sweep. The self-contained tracker — no background daemon, no premature `drafting` rows.
---

You are running `/job-search-track` — the **track** stage of the loop. Today's date is in your system context.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before anything. If `config.json` is missing, tell the user to run `./setup.sh` and stop.

## The model (see `docs/PRD.md` §4)

A role lives in `queue.md` (marked `✎ DRAFTED` once materials are staged by `/job-search-draft`) until you actually apply. **The tracker only ever holds roles you applied to** — no `drafting` status, no rows for roles you never pursued. This command is the bridge.

## Invocation

`/job-search-track <action> ["Company / Role"]`

- `applied "Company / Role"` → create the tracker row, remove the role from `queue.md`. (Default action if a role is named with no verb.)
- `screen | onsite | offer | rejected "Company / Role"` → advance an existing tracker row's status.
- `sweep` → run the interactive Gmail confirmation sweep over open applications (needs Chrome/Gmail; proposes status changes).
- (no args) → print the tracker funnel summary (counts by status) + flag rows whose `Next step` is overdue.

## The tracker schema — 9 columns

```
| Company | Role | Status | Origin | Human conv | Applied | Next step | Contact | Notes |
```

- **Status:** `applied → screen → onsite → offer` (or `rejected` at any point).
- **Origin:** `warm` or `cold`. Set `warm` only if a warm path actually got you in — a referral **filed**, a contact who **brokered an intro**, or genuine **inbound** (they reached out first). A recruiter engaging *after* a cold portal apply, or you DMing contacts, is still `cold`. Default `cold`. (Check the role's `networking/contacts-<slug>.md` for a Tier 0–3 path to decide.)
- **Human conv:** `none` default; set `referral`/`recruiter`/`HM` only once the *other side* engaged — never from "I sent a DM."

## Action: `applied`

1. Find the role in `queue.md` (match on Company + Role, case-insensitive). If it's `✎ DRAFTED`, pull its staged-file slug + judge note from the Why cell. If it's not in the queue, ask the user for the basics (it may be a role drafted long ago or applied off-system).
2. **Append the 9-column row** to `${JOBSEARCH_DIR}/applications/tracker.md`:
   `| {Company} | {Role} | applied | {warm/cold} | none | {today} | recruiter screen / follow up in 7d | {top contact from contacts-<slug>.md, if any} | resume+cover staged ({slug}); judge {scorecard} |`
3. **Remove the role's row from `queue.md`** (it lives in the tracker now). Preserve the rest of the queue verbatim.

### Newline-safe append — prevents the `||` row-concatenation bug (do NOT skip)
- **Never** anchor an Edit on the previous row's trailing ` |` and append ` | {Company} …` after it. That yields `… || {Company}` — two rows fused onto one physical line, which silently breaks the dashboard render and the funnel counts.
- **Do** insert the new row on its own line immediately **ABOVE the `**Status values` legend line** (a stable anchor near the bottom of the table). The inserted text is exactly `{full row}\n` with the legend line unchanged after it. Every data row occupies exactly one line: ends in ` |` then a single `\n`.
- **No literal `|` inside any cell** (esp. Notes — pasted email subjects like "Thank you for applying to {Company} | Senior PM" contain one). A raw `|` is a phantom column break: replace it with `—` or `/` (or escape as `\|`). Each data row must have **exactly 9 cells / 10 pipes**.
- **Verify after writing (REQUIRED):** `grep -c " || " applications/tracker.md` must return `0`, AND every data row must have 10 pipes (`awk -F'\|' '/^\| / && NF!=11'` prints nothing). If ≥1, split the fused rows before finishing.

## Action: `screen | onsite | offer | rejected`

Find the tracker row (Company + Role). Update its **Status**; refresh **Next step** to the next concrete action (e.g. `prep onsite — /job-search-prep "Company / Role"`); append a dated note to **Notes**. Don't change `Origin`/`Applied`. On `screen`/`onsite`, suggest running `/job-search-prep`.

## Action: `sweep` (interactive — needs Chrome + Gmail)

Reconcile open applications against your inbox (this is the on-demand replacement for a background reconciler):
1. Read `tracker.md`. For each row with status `applied`/`screen`/`onsite`, search Gmail from the company domain (and `ashbyhq.com`/`greenhouse.io`/`myworkday.com`) since the `Applied` date.
2. Scan for unambiguous state-change signals: confirmation ("application received"), screen invite ("schedule a call," "next steps"), onsite invite, rejection ("unfortunately," "not moving forward").
3. **Propose** each change to the user (`Update {Company} {Role} → {status}? (y/n)`); honor the answer; never auto-update on ambiguous text.
4. Caps: ≤5 Gmail navigations per sweep; ≥2s pacing. If >5 open rows, sweep the 5 oldest by `Applied` first.

## Report

```
✓ Tracked — {action}: {Company} — {Role}
Funnel: applied {N} · screen {N} · onsite {N} · offer {N} · rejected {N}   (warm {W} / cold {C})
{next-step nudges for any overdue rows}
```

## Edge cases
- **Role not in queue on `applied`:** ask for Company/Role/Origin and create the row anyway (don't block).
- **Tracker has no `**Status values` legend anchor:** append at end of the table and add the legend line. Re-verify pipe counts.
- **`sweep` with no Chrome/Gmail:** say so and skip; the user can advance status manually.
