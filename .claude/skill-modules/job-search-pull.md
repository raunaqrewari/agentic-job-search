---
description: Pull LinkedIn Saved Jobs, run agent-driven search for matching roles, click Save on LinkedIn for top picks, map mutuals, and update the learning priorities. Interactive only — requires your logged-in Chrome session. Run 2–3× per week.
---

You are running `/job-search-pull` — the Chrome MCP driver for the agentic job-search workflow. Today's date is in your system context.

This command **always runs interactively**. It is never headless and never scheduled. You are at the keyboard with Chrome open.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before doing anything.

## What this command does (v2)

1. Reads what's currently in LinkedIn Saved Jobs.
2. **Detects three learning signals** by diffing against the prior pull: you-saved-this-week (positive), you-unsaved-this-week (negative), and direct feedback in `priorities.md`.
3. Runs LinkedIn search for new roles matching `priorities.md`.
4. **Writes back to LinkedIn** — clicks "Save" on roles the agent thinks fit (max 5 per pull, with your confirmation before clicking).
5. Maps mutuals per new company → `networking/warm-intros.md`.
6. **Updates `priorities.md`** with new observed patterns from this pull's signals.
7. Reports back.

## Flags

Check `$ARGUMENTS`:
- `--no-save` → skip the write-back step (Saves nothing on LinkedIn; queue.md still gets agent finds tagged `(search)`).
- `--no-search` → skip the LinkedIn search step (just pull Saved Jobs + map mutuals + learning signals).
- `--no-boards` → skip the public-board sweep (Step 7.5). Useful when you only want LinkedIn.
- `--rank` → after queue is updated, fetch each new role's JD and write a rank/why per row (default is rank-by-judgment without JD fetch).
- No flag → full flow.

## Step 1 — Pre-flight

This skill uses the `chrome-devtools` MCP server (Google's `chrome-devtools-mcp`), which attaches to your running Chrome over CDP at `http://127.0.0.1:9222`. Chrome must be launched with `--remote-debugging-port=9222` so the logged-in LinkedIn session is reachable.

1. List open tabs via `mcp__chrome-devtools__list_pages`.
2. If the call errors with "could not connect" or similar, stop: *"Chrome isn't running with remote-debugging-port=9222. Quit Chrome, relaunch it with the `--remote-debugging-port=9222` flag, then re-run."*
3. If no tabs, open one with `mcp__chrome-devtools__new_page`. Otherwise pick the most relevant tab via `mcp__chrome-devtools__select_page`.
4. Navigate to `https://www.linkedin.com/feed/` via `mcp__chrome-devtools__navigate_page`. Then `mcp__chrome-devtools__take_snapshot` to confirm a logged-in feed (presence of a profile link in the snapshot).
5. If you see a login form, stop: *"LinkedIn isn't logged in. Log in manually in that Chrome window and re-run."*

Then confirm with the user: *"Chrome + LinkedIn ready. Starting pull (will Save up to 5 new roles on LinkedIn after showing you the list). Proceed? (y)"* — wait for `y`.

## Step 1.5 — Gmail tracker sweep (interactive only)

Before touching LinkedIn, sync `applications/tracker.md` with what's in your Gmail. Pattern documented in `[[feedback-application-tracking]]`.

1. Read `${JOBSEARCH_DIR}/applications/tracker.md`.
2. For each row with status `applied`, `screen`, or `onsite`, build a Gmail search URL:
   ```
   https://mail.google.com/mail/u/0/#search/from%3A(<company-domain>+OR+ashbyhq.com+OR+greenhouse.io+OR+myworkday.com)+after%3A<applied-date-YYYY/MM/DD>
   ```
3. `mcp__chrome-devtools__navigate_page` to that URL; `wait_for "Search results"`; `take_snapshot`.
4. Scan the result list for new messages since the `Applied` date. Look for state-change signals in the snippet:
   - Confirmation arrived (verifies status `applied` is correct, or upgrades `drafting` if you applied outside this agent): "Thank you for applying," "application received."
   - Screen invite: "schedule a call," "we'd like to chat," "next steps," "recruiter conversation."
   - Onsite invite: "onsite," "in-person interview," "virtual onsite."
   - Rejection: "unfortunately," "not moving forward," "decided not to," "after careful consideration."
5. For each row that has a clear, unambiguous transition signal, propose the update to the user:
   > *"Tracker update: {Company} {Role} — new email from {sender} on {date}, looks like {transition reason}. Update status to `{new status}`? (y/n)"*
   Honor the answer; don't auto-update on ambiguous body text.
6. Capture the Gmail thread ID into the tracker Notes column for any row you updated (path segment after `#search/.../`).
7. Cap: ≤5 Gmail navigations per pull. Pacing: ≥2s between same-domain navs. If tracker has more than 5 open applications, sweep the 5 oldest by `Applied` date this pull, the rest next time.

If no Chrome (e.g., pull launched with `--no-chrome` — not yet a flag on this skill but reserved): skip Step 1.5 entirely and note in the final report: *"Skipped Gmail sweep — no Chrome attached. Tracker may be stale."*

## Step 2 — Read inputs in parallel

In one batched tool call:
1. Read `${JOBSEARCH_DIR}/queue.md`
2. Read `${JOBSEARCH_DIR}/applications/tracker.md`
3. Read `${JOBSEARCH_DIR}/saved-jobs-raw.md`
4. Read `${JOBSEARCH_DIR}/networking/warm-intros.md`
5. Read `${JOBSEARCH_DIR}/priorities.md`
6. Read `${WORKHISTORY_DIR}/synthesis/positioning.md`

## Step 3 — Scrape current Saved Jobs

**URL must include `?cardType=SAVED`**:

```
https://www.linkedin.com/my-items/saved-jobs/?cardType=SAVED
```

The bare URL `/my-items/saved-jobs/` lands on the "In Progress" tab and shows only stale applied roles. Symptom check: if the snapshot returns just a single role marked `"No longer accepting applications"`, you're on the wrong tab.

**Extraction (combo, neither tool alone works):**
- **Card text** (Company, Role title, Location, Posted date): `mcp__chrome-devtools__take_screenshot` of the visible viewport. Read it visually.
- **URLs**: `mcp__chrome-devtools__take_snapshot` to get the DOM/accessibility tree. Job-card link refs come through cleanly as `https://www.linkedin.com/jobs/view/<id>/?refId=...`. Strip the `?refId=` query to canonical form: `https://www.linkedin.com/jobs/view/<id>/`.

Pagination: 10 per page. Click the page-number button via `mcp__chrome-devtools__click` using the ref from the snapshot — if click fails ("detached"), re-snapshot and retry once. Cap: **3 pages max per pull**.

For each saved job extract:
- Company (exact name as posted)
- Role title
- Location
- Posted date ("4d ago" → today minus 4 days; "2w ago" → today minus 14 days)
- URL (canonical)
- Seniority (Senior / Staff / Principal / VP — infer from title)

## Step 4 — Diff against prior pull (LEARNING SIGNALS)

Find the latest `## Pull — ...` section in `saved-jobs-raw.md`. List its rows.

Compare current Saved Jobs to that prior section, plus to `queue.md` (so an un-save from way back also counts if the role is still in queue.md).

Three signal categories:

**A. Agent saves you kept** (saved by agent in prior pull AND still in current Saved Jobs)
- Neutral. Update nothing.

**B. Agent saves you removed** (saved by agent in prior pull, missing from current Saved Jobs)
- **Strong negative signal.** Agent misread criteria for that role.
- For each: pull the role attributes (company, title, AI angle, seniority, JD keywords if available). Add to a "to learn from" list for Step 9.

**C. New roles you saved manually** (in current Saved Jobs, NOT in prior pull's section, NOT marked agent-saved anywhere)
- **Strong positive signal.** You found these yourself — the pattern is worth amplifying.
- For each: pull attributes. Add to "to learn from" list.

Cross-check against `queue.md` rows tagged `(agent-saved)` to distinguish agent-Saves from your own Saves correctly.

If `saved-jobs-raw.md` is empty (first pull), there's no diff — skip B and C. Mark all current rows as "first pull baseline."

## Step 5 — Append to saved-jobs-raw.md

Append a new section:

```markdown
## Pull — {YYYY-MM-DD HH:MM}

Source: LinkedIn Saved Jobs ({N} entries scraped, {M} pages)
Diff vs prior pull: +{K_user} user-saved, −{K_unsaved} user-removed (agent had Saved)

### Saved Jobs (current state, complete)
| # | Company | Role | Location | Posted | URL | Origin |
|---|---------|------|----------|--------|-----|--------|
| ... | ... | ... | ... | ... | ... | user-since / agent-{date} / baseline |

### Removed since prior pull (user un-Saved)
- {Company} — {Role} — _was agent-Saved on {prior pull date}_
- ...

### Agent-Saved this pull (Step 8 output, append after Step 8 completes)
- {Company} — {Role} — saved at {HH:MM}
- ...
```

The `Origin` column is the key new field. Values:
- `baseline` — first pull, origin unknown
- `user-since` — appeared without agent action (positive signal source)
- `agent-{YYYY-MM-DD}` — Saved by agent on that pull date

Never edit prior sections.

## Step 6 — Dedupe and append to queue.md

For each scraped Saved Jobs row, check:
- Already in `queue.md` (match on URL)? → skip
- Already in `applications/tracker.md` (match on Company + Role)? → skip
- Otherwise → new row to append.

**Resolve to the ATS link before appending (URL hygiene — see [`discovery.md`](${JOBSEARCH_DIR}/discovery.md) § URL hygiene):** for each new role, click through the LinkedIn "Apply" button to capture the underlying company-ATS URL (greenhouse/ashby/lever/workable/smartrecruiters/Workday) and store **that** as the row's canonical URL — a LinkedIn URL can't be liveness-checked headlessly and rots silently. Keep the LinkedIn id in the `Why`/note for reference. If the apply flow is Easy-Apply-on-LinkedIn (no off-site ATS), store the LinkedIn URL but tag the row `liveness:needs-chrome`.

Append new rows to `queue.md` with `Pulled = today`, blank `★`, blank `Rank` / `Why`.

## Step 7 — LinkedIn search for new roles (skip if `--no-search`)

**Note on coverage hierarchy:**
- LinkedIn's own daily saved-search emails (Module 0 of `/job-search inbound`) cover ~80% of the role-discovery work this Step does. If your saved-searches are firing, `/job-search inbound` adds them to `queue.md` automatically.
- This Step 7 is the *agent-driven supplement* — queries in `priorities.md` may have evolved beyond the saved-searches, or one-off keyword pulls you ask for.
- A LinkedIn Jobs Search Export tool (deferred) will eventually replace this Step with clean, paginated, sponsored-free results.

### Step 7.1 — Take queries from discovery.md (single source of truth)

Read [`discovery.md`](${JOBSEARCH_DIR}/discovery.md) → "Role-attribute query set". That file is the SSOT for what to search (maintained by the weekly learning loop + `interview-capture`); **do not hand-invent default queries here.** Pick 3 of its live queries that best match the current highest-weight bands (rotate which 3 across pulls so coverage spreads). Translate each into the LinkedIn faceted-search form in Step 7.2.

(`discovery.md` imports its themes from `priorities.md`; if `discovery.md` is somehow missing, fall back to reading `priorities.md` "Current focus" + "Observed patterns" and synthesizing 3 queries, then flag that `discovery.md` should be created.)

### Step 7.2 — Construct faceted search URLs

For each query, build the LinkedIn search URL **with explicit facets** (don't rely on keyword alone — LinkedIn's relevance ranking pollutes results with sponsored noise):

```
https://www.linkedin.com/jobs/search/?keywords={encoded}&f_TPR=r604800&f_E=4%2C5%2C6&f_WT=2%2C3&geoId=103644278
```

Facets:
- `f_TPR=r604800` — past 7 days
- `f_E=4,5,6` — Mid-Senior (4) + Director (5) + Executive (6) — covers Senior, Staff, Principal, VP. Filters out entry/associate.
- `f_WT=2,3` — Remote (2) + Hybrid (3). Filters out On-site outside your metro.
- `geoId=103644278` — United States.
- Optional: `f_C={companyId}` — company-locked search (needs company ID lookup first; skip if not pre-resolved).

### Step 7.3 — Scrape + filter

- `mcp__chrome-devtools__navigate_page` to the faceted URL; wait 4s for SPA render.
- `mcp__chrome-devtools__take_snapshot` for the result list.
- Extract candidate rows.

**Filter rules — apply IN ORDER:**

1. **Drop sponsored ads:** any row whose visible text contains `Promoted`, `Sponsored`, or `Ad` (case-insensitive substring match on the rendered card text). These are LinkedIn's paid placements — not search hits. Example failure mode: a company-name keyword search returns unrelated companies' rows because they were Promoted; the actual matching roles sit below the fold.
2. **Keyword-relevance guard:** if the search keyword names a specific company, reject rows whose Company column doesn't contain that company name. Catches when LinkedIn's recall is too loose.
3. **Anti-patterns:** drop any result that matches an anti-pattern in priorities.md.
4. **Hard filters:** drop any not US-based, not Senior+, etc. (Should already be enforced by facets; double-check for edge cases LinkedIn missed.)

Pull first page (~25 results) after filtering. If the filtered set is <5, log a coverage note ("LinkedIn search returned mostly sponsored for `{query}` — consider migrating to a dedicated Jobs Export tool").

## Step 7.5 — Public-board sweep (skip if `--no-boards`)

Sweep four public job boards to surface roles LinkedIn under-indexes (AI-native startups, fintech, SMB-PM territory). All four use the existing `chrome-devtools` MCP — no new tooling.

**Boards:**

| Board | URL | Source tag | Notes |
|---|---|---|---|
| YC Work at a Startup | `https://www.workatastartup.com/companies?role=product%20manager&role_type=eng&sortBy=created_desc&layout=list-compact` | `yc` | Public, no login. Card text has company + role + comp. |
| Wellfound | `https://wellfound.com/jobs?role_types[]=Product+Manager&seniority[]=senior&seniority[]=staff&seniority[]=principal&remote_preference=remote_open` | `wellfound` | Login-gated. Skip if login wall renders. |
| BuiltIn | `https://builtin.com/jobs/product?search=Product+Manager&experience=senior_level%2Cmid_level_manager&remote=ANY_REMOTE` | `builtin` | Public, no login. Enterprise/fintech-heavy. |
| HN Who's Hiring | Latest `Ask HN: Who is hiring? (Month YYYY)` thread on news.ycombinator.com | `hn` | Manual Ctrl-F for "Product Manager" / "PM" in comment thread. |

**Per-board procedure:**

1. `mcp__chrome-devtools__navigate_page` to the URL.
2. `mcp__chrome-devtools__wait_for` 3s for SPA / content render.
3. `mcp__chrome-devtools__take_screenshot` (card text) + `mcp__chrome-devtools__take_snapshot` (URLs).
4. Extract candidate rows: Company, Role, Location (if visible), Posted (if visible), URL.
5. Apply hard filters from `priorities.md` → "Hard filters" section:
   - US-based / Remote / your metro only
   - Seniority Senior / Staff / Principal / VP (drop bare "Product Manager" unless JD context shows senior)
   - Not in anti-patterns
6. Dedupe by **Company + Role** match (not URL — boards use different URL schemes than LinkedIn for the same role) against `queue.md` and `applications/tracker.md`.
7. Append new rows to `queue.md` with:
   - `Source` = board tag (`yc` / `wellfound` / `builtin` / `hn`)
   - `Pulled` = today
   - blank `★`, `Rank`, `Why` (Rank + Why filled by Step 11 if `--rank` is set)

**Board-specific gotchas:**

- **Wellfound login check:** if the snapshot shows a login wall ("Sign up to view jobs" or similar), skip Wellfound and note in report.
- **HN Who's Hiring URL discovery:** start at `https://news.ycombinator.com/submitted?id=whoishiring`. The first item titled `Ask HN: Who is hiring? ({current month})` is the latest thread.
- **HN scrape:** the thread has hundreds of top-level comments. `take_snapshot` the comment tree, filter to comments containing "PM" / "Product Manager" / "Senior PM", extract Company (usually first bolded line of comment) + Role + location markers (`REMOTE`, `SF`, `NYC`). Comments without an explicit Senior+/Staff/Principal qualifier are excluded.
- **BuiltIn pagination:** cap 2 pages.
- **YC list-compact view:** the `layout=list-compact` query gives a denser results page — fewer scrolls.

**Caps:**
- ≤2 pages per board
- ≥2s pacing between same-domain navigations
- If a board returns 0 PM-tagged rows after filtering, log it in the report (don't retry)
- Total board sweep should finish in <2 min

**Output:** rows appended to `queue.md` with their `Source` tag. Boards do NOT trigger Step 8 (LinkedIn Save write-back is LinkedIn-only). Boards DO feed Step 10 (mutuals mapping), Step 11 (`--rank` scoring), and Step 12 (report).

## Step 8 — Write-back: click "Save" on LinkedIn (skip if `--no-save`)

Score remaining search results against `priorities.md`. Pick top **5 max** (less if fewer pass the hard filters).

**Show the user before clicking anything:**

```
Found {N} new roles from search. Top {K ≤ 5} to Save on LinkedIn:

1. {Company} — {Role} ({Location}) — {1-line why this fits priorities.md}
   {URL}
2. ...

Proceed to click Save on these {K}? (y / type numbers to skip, e.g. "1,3" to skip those / n to skip all)
```

Wait for response. Honor skips.

For each role to Save:
1. `mcp__chrome-devtools__navigate_page` to the job URL.
2. `mcp__chrome-devtools__wait_for` (1s) then `mcp__chrome-devtools__take_snapshot`. Locate the "Save" button (usually labeled "Save" or has a bookmark icon, top of the job card).
3. `mcp__chrome-devtools__click` on the Save ref. `wait_for` 2s.
4. Verify with a follow-up `take_screenshot` — button should now read "Saved" or "Unsave."
5. **Wait 3–5s (`mcp__chrome-devtools__wait_for`) before the next save.** Bot pacing.

For each Save:
- Append to `queue.md` immediately (don't batch — if a Save fails mid-loop, partial state is recoverable).
- Tag in the saved-jobs-raw.md Step 5 section under "Agent-Saved this pull."

Cap: 5 Saves per pull. Cap: 3s minimum pacing between Saves.

## Step 9 — Update priorities.md from signals

If Step 4 surfaced any user-saved or user-removed roles, AND/OR if priorities.md has changed since last pull (you may have edited it):

Read priorities.md afresh. Update:

**`## Observed patterns` section:** if ≥2 user-saved roles share a salient attribute the criteria don't capture, OR ≥2 agent-saved-then-removed roles share an attribute, append a bullet:
> `- {today}: {N user-saved} roles share {pattern} (e.g., "all are <500-person AI infra startups"). Weighting +{small/medium/large}. Source: {role names}.`

**`## Anti-patterns` section:** if a removal pattern is consistent (e.g., you removed 3 roles all at enterprise SaaS >5000 employees):
> `- {pattern} ({example companies}): {hypothesis why}. Triggered by: {N un-saves}.`

**`## Feedback log` section:** always append a row:
> `| {today} | {signal summary: e.g., "1 user-saved, 2 user-removed"} | {what was added/changed above, or "no rule change"} |`

**Be conservative.** Don't add patterns from a single data point. Don't overwrite `## Current focus` (that's yours). Stay within the bounds of `## Observed patterns` and `## Anti-patterns`.

If no learning signals this pull: write only the feedback log row (`no rule change`).

## Step 10 — Map mutuals for new companies

Identify unique companies from rows added to queue.md this pull (Steps 6, 7.5, and 8). Skip companies already covered in `warm-intros.md` from within the last 14 days.

**Cap: ≤10 companies per pull.** If more, do the first 10, defer the rest.

For each:
1. `mcp__chrome-devtools__navigate_page` to `https://www.linkedin.com/company/{slug}/people/`. If 404, search and follow.
2. `take_screenshot` + `take_snapshot`. Extract visible mutual connections (count + names + roles).
3. Update `networking/warm-intros.md` for that company.

Pacing: wait 2–3s between company-page navigations.

## Step 11 — (only with `--rank`) Score and annotate queue rows

For each row in `queue.md` with blank `Rank`:
- Navigate to URL, read JD (cap: 10 JD fetches per pull).
- Score using `priorities.md` in order: **hard filters** (gate — Discipline = Product-PM-only, seniority, US, anti-patterns → Skip) → **Layer 3** tier (`Ideal × Demonstrated`) → **Layer 4** 0–100 rank score (incl. the location penalty and the standing weight adjustments).
- Write the **Tier** (1/2/3-Skip/Skip), the **Layer-4 score** (0–100) in `Rank`, and `Why` (top 2 score drivers + any location penalty).

If `--rank` not passed, leave Rank blank. `/job-search-draft` will score on-the-fly anyway when it reads each JD.

## Step 12 — Report back

Output to the user (and nothing else):

```
Pull complete — {YYYY-MM-DD HH:MM}

Saved Jobs:           {N} on LinkedIn currently
  + {K_user} user-saved since last pull
  − {K_unsaved} agent-saved that you removed
LinkedIn search:      {N_search} new roles surfaced
Boards (Step 7.5):    {N_yc} YC, {N_wellfound} Wellfound, {N_builtin} BuiltIn, {N_hn} HN  (skipped: {list})
Saved by agent:       {K_saved} new on LinkedIn (queue.md updated)
Mutuals mapped:       {list of companies}
Priorities updated:   {summary of any rule changes, or "no rule change"}

Tier distribution (this pull): T1={N_T1} / T2={N_T2} / T3 Skip={N_T3} / Skip={N_Sk} / Unvetted={N_U}
  Of T3 Skips: {N_ideal_pass_domain_fail} were "ideal-pass / domain-fail" (the failure mode the new tier logic catches).

Top picks added to queue.md:
1. {Company} — {Role} — Tier {N} ({Ideal band} + {D-domain}) — {1-line why}
2. ...

Next step: mark ★ in queue.md, run /job-search-draft.
```

If any new company has ≥3 mutuals in warm-intros.md, flag it: *"{Company} has {N} mutuals — warm intro path before applying."*

If priorities.md got a meaningful update, flag it: *"priorities.md learned a new pattern: '{pattern}'. Review and edit Current focus if needed."*

## Anti-automation rules (apply throughout)

- ≤10 company-page visits per pull
- ≤10 JD fetches per pull (only with `--rank`)
- ≤3 search queries per pull
- ≤5 Save-clicks per pull
- ≥2s between same-domain navigations; ≥3s between Save clicks
- Never iterate Saved Jobs pages >3
- If LinkedIn shows CAPTCHA or "unusual activity," stop immediately

## Edge cases

- **First run** (queue.md and saved-jobs-raw.md both empty): no diff in Step 4; all current Saved Jobs are baseline. Search + Save still runs.
- **No saved jobs at all:** the diff is moot; tell the user, suggest seeding 5–10 LinkedIn Saves manually before next pull. Search + Save still useful.
- **Chrome MCP error mid-scrape:** save whatever was scraped so far to `saved-jobs-raw.md` with a note `(partial — {reason})`. Don't update queue.md from a partial pull.
- **Save button missing or disabled** (role expired): skip and note in report. Don't fail the pull.
- **priorities.md edited by the user between pulls:** read the new version; the agent's Step 9 update layers on top.


---

## Final step — Field-notes trigger check

Before returning to the user, run the canonical field-notes trigger procedure documented at [`${JOBSEARCH_DIR}/field-notes.md` → "How modules invoke the trigger system"](${JOBSEARCH_DIR}/field-notes.md#how-modules-invoke-the-trigger-system-canonical--referenced-from-skills).

In short: check the 5 trigger conditions; if any fired clearly, pre-draft the entry, ask the user the 60-sec-pitch question, append (or log to Skipped pauses on `skip` reply). Single ask per run, max. Never blocks the main work — this is the very last step after the run summary is delivered.
