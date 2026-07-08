---
description: The discover + rank stage. Reads discovery.md, pulls from all available channels — Gmail job-alert digests, WebSearch of the role-query set, ATS sweeps, and (interactive only) LinkedIn Saved Jobs — dedupes, liveness-verifies + scores via priorities.md, writes vetted Tier-1/2 rows to queue.md, builds the daily top-3 apply-slate, and pre-drafts it via the draft sub-pipeline. Mode-aware: the headless daily run (--headless) skips Chrome and relies on Gmail saved-search alerts as the LinkedIn proxy; an interactive run also reads LinkedIn Saved Jobs via Chrome.
---

You are running `/job-search-discover` — the **discover + rank** stage of the loop. Today's date is in your system context.

This is the headless, no-prompt counterpart to `job-search-pull.md` (which is Chrome/interactive). It runs the channels proven headless in `priorities.md`'s feedback log — **your Gmail job-alert digests, WebSearch on the discovery query set, and ATS WebFetch** — and never attempts LinkedIn scraping, Save write-back, or contact mapping. Those are flagged as TODOs for the next interactive session.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before doing anything.

**Goal:** keep the pipeline full — surface ~3–5 fresh JD-vetted Tier-1/2 roles per run, then prioritize the *entire* actionable queue into **today's top-3 apply slate** and pre-stage materials for those 3, so there is always something review-and-apply ready.

## Modes / flags

Check `$ARGUMENTS`:
- `--headless` → no prompts; all writes direct; structured summary at the end (no final question). This is how the daily automation (launchd on macOS / cron on Linux) invokes it. **Default to this behavior whenever the flag is present.**
- (no `--headless`) → identical pipeline, but you may show the user the candidate list before drafting and ask "draft these top {K}? (y/n)". Use this for the interactive dry-run.
- `--no-draft` → do Steps 1–7.5 + 10 only (refresh + score + build the apply-slate and star the top 3; skip drafting).
- `--max-draft=N` → cap auto-drafts this run (default 3 = the daily apply-slate).
- `--learn` → run the weekly learning + reflect step (see bottom) instead of / in addition to the sweep.

## Step 0.5 — Mode detection (Chrome only when interactive)

- **`--headless` (daily automation — launchd on macOS / cron on Linux):** NEVER use Chrome. If any step needs Chrome / LinkedIn DOM scraping, **skip it and log a TODO.** LinkedIn coverage comes from your Gmail saved-search alerts (Step 2). Tools: Read/Write/Edit/Glob/Bash, `WebSearch`, `WebFetch`, Gmail MCP (`search_threads`/`get_thread`).
- **Interactive (no `--headless`):** additionally read **LinkedIn Saved Jobs via Chrome** (Step 2.5) when `chrome-devtools` is reachable. This makes `discover` the unified entry point — your manually-saved LinkedIn roles *plus* new external finds. If Chrome isn't running on `:9222`, skip Step 2.5 and note it (don't error).

## Step 1 — Read inputs (parallel batch)

In one batched call:
1. `${JOBSEARCH_DIR}/discovery.md` — the query set + source registry + optional company list
2. `${JOBSEARCH_DIR}/priorities.md` — hard filters + Layer 3 tier + Layer 4 score
3. `${JOBSEARCH_DIR}/queue.md` — for dedupe + current tier distribution
4. `${JOBSEARCH_DIR}/applications/tracker.md` — for dedupe (don't re-surface applied/in-flight roles)
5. `${WORKHISTORY_DIR}/synthesis/positioning.md` — demonstrated domains for scoring + drafting

## Step 2 — Harvest Gmail job-alert digests (primary backbone)

Parse your job-alert digest emails via the Gmail MCP — **no Chrome.** This is the role-first, company-agnostic layer that covers ~80% of discovery; it's driven by the LinkedIn saved-searches + aggregator/newsletter subscriptions that mirror `discovery.md`'s query set. (Set those up once — see `discovery.md` → "Headless source registry".)

1. **Search** recent job-listing digests via `search_threads`. Tag each parsed role with a `source:` value so you know which board surfaced it:
   - `from:(jobalerts-noreply@linkedin.com OR jobs-noreply@linkedin.com) newer_than:2d` → `source-gmail` (LinkedIn saved-search alerts + recommendations)
   - your aggregator + newsletter digest senders, e.g. `from:(<aggregator> OR <newsletter>) newer_than:3d` → `source-gmail`
   - a unified `label:Jobs` if you route all boards there: `label:Jobs newer_than:3d`
2. **Parse** the high-signal threads with `get_thread`: regex out **Company, Role, Location, posting URL** from the body (prefer the direct ATS/company URL when present, else the LinkedIn view URL). Gmail honors a synthetic "open thread" to read the body.
3. **Cross-board dedupe before adding** — the same role surfaces from multiple boards. Drop a candidate if (a) its LinkedIn job-view id `(/jobs/view/<N>/)` matches an existing `queue.md`/`tracker.md` URL, or (b) `(company, normalized_title)` (strip "(Remote)", "- <metro>", level suffixes) matches an existing row. Keep the first surface; note extra sightings as a high-signal cross-board confirmation.
4. Collect survivors into the candidate pool. Cap ~30 parsed candidates from Gmail.

*(This is the one piece of the former inbound flow worth keeping — the headless LinkedIn proxy. Recruiter/DM/profile-viewer/invitation mining is intentionally out of scope.)*

## Step 2.5 — Pull LinkedIn Saved Jobs (interactive / Chrome only)

**Skip entirely if `--headless` or Chrome isn't reachable on `:9222`** (note it in the run log: "LinkedIn Saved Jobs skipped — headless / no Chrome; covered by Gmail alerts"). When Chrome IS available, read your manually-saved roles so `discover` is the superset of discovery, not just external finds:

1. Reuse `job-search-pull.md` Step 3 logic — navigate to `https://www.linkedin.com/my-items/saved-jobs/?cardType=SAVED` (the `?cardType=SAVED` is required), scrape cards (company, role, location, posted, URL), cap 3 pages.
2. **Resolve to the external ATS link, then read the JD from THERE (the critical bit):** for each saved role, click through "Apply" to the underlying company ATS (greenhouse/ashby/lever/Workday), capture that URL as canonical, and fetch the **JD + liveness from the ATS posting** (via its JSON API where available — Step 6) — not from the LinkedIn card or page. A LinkedIn URL can't be liveness-checked later. Keep the LinkedIn id in a note. (≤5 LinkedIn navigations beyond the saved-jobs pages; ≥2s pacing; stop on CAPTCHA.)
3. Add the saved roles to the candidate pool alongside the Gmail + WebSearch finds. They flow through the same dedupe (Step 5), liveness+score (Step 6), and slate (Step 7.5).

**Vet saves via their EXTERNAL ATS link this run — never tier from the card; the save is NOT a priority signal.**
- **(1) The card is not enough.** Click into the saved job, follow the **"Apply" button to the external company ATS** (greenhouse/ashby/lever/Workday — LinkedIn shows "Responses managed off LinkedIn"), and read the **JD + liveness from the ATS posting**, not from the LinkedIn card or page. Store the ATS URL as the row's canonical URL.
- **(2) Tier/rank purely on Ideal × Demonstrated + Layer 4 (positioning + priorities).** The fact that you saved a role is **provenance only — it adds NO excitement/priority points** (saves are often exploratory/noisy). Do not let "you saved it" lift a tier or break a slate tie.
- Lesson from practice: card-only saves are routinely mis-tiered; on reading the real JD the tier often shifts — let the JD drive the tier, not the save.

**Resolution gotchas (the apply link is rarely a clean one-hop):**
- LinkedIn wraps the destination in a **safety redirect** `linkedin.com/safety/go/?url=<encoded>` — decode the `url=` param to get the real target (do this in `evaluate_script`, don't click).
- That target may be an **ad-network hop** (e.g. Appcast `click.appcast.io/...`) → follow it to the final company ATS (e.g. a Workday-backed careers domain).
- Some ATS postings are **unlisted on the public board** (LinkedIn-paid distributions, `utm_source=linkedinpaid`) — the board JSON API won't return them, so liveness-verify the **direct posting URL** (e.g. `jobs.ashbyhq.com/{org}/<id>`) in Chrome instead. Note the board casing matters (`{Org}` ≠ `{org}`).

(This is the *read* of Saved Jobs. The LinkedIn *write-back* — clicking Save on agent picks — and mutuals mapping stay in `/job-search-pull`.)

## Step 3 — WebSearch the discovery query set

For each query in `discovery.md` → "Role-attribute query set" → "Concrete WebSearch queries" (rotate ~6–8 per run; vary which by run so coverage rotates):
1. Run `WebSearch`.
2. From results, keep greenhouse/ashby/company-ATS JD URLs that look like a specific role posting (not a board index). Keep the WebSearch *result snippet* alongside each URL — it's a reliable fallback when fetch is thin (see Step 6).
3. Resolve each promising URL to its **ATS JSON API** (see Step 6 — do NOT fetch the HTML job page) to confirm it's live + extract the JD. Cap ~10 resolutions in this step.

## Step 4 — ATS sweep of the high-conviction company list (deterministic)

For the (secondary) company list in `discovery.md`, **prefer the deterministic client over scraping** — it returns the board's live postings as clean JSON and is far more reliable than an LLM reading an HTML board (a stale board once yielded 8/13 dead roles in testing):

```bash
python3 tools/ats-search.py search greenhouse {slug}    # or: ashby | lever
python3 tools/ats-search.py search greenhouse {slug} --query "product manager" --limit 15
```

Each result is `{ats,id,title,location,department,url,updated}`. Run it for any company with a known ATS + slug (Greenhouse/Ashby/Lever). Extract net-new Senior+ Product-PM roles. Cap ~8 companies per run. For SmartRecruiters/Workable/Workday (not yet in the client), fall back to their JSON endpoint (Step 6) or `WebFetch`. Supplementary to Steps 2–3, not the backbone. *(Extend the client with a new ATS: see `tools/README.md`.)*

## Step 5 — Dedupe (reuse pull Step 6 logic)

For each candidate, drop it if:
- URL already in `queue.md`, OR
- Company + Role already in `queue.md` OR `applications/tracker.md`.

Also dedupe within the run's own pool (same role surfaced by Gmail + WebSearch). Keep the candidate with the most direct ATS URL.

## Step 6 — Liveness-verify + extract JD via ATS JSON API, then score

**CRITICAL: never score off the HTML job page.** A scraped HTML page can render thin-but-not-error for a *dead* role (a closed role was once scored Tier 1 while actually 404'd). Instead resolve each candidate to its ATS **JSON API**, which 404s when dead and returns the full JD when live:

| ATS (URL host) | JSON endpoint to fetch instead |
|---|---|
| `job-boards.greenhouse.io/{co}/jobs/{id}` | `https://boards-api.greenhouse.io/v1/boards/{co}/jobs/{id}` |
| `jobs.ashbyhq.com/{org}/{id}` | `https://api.ashbyhq.com/posting-api/job-board/{org}` (find the posting by id) |
| `jobs.lever.co/{co}/{id}` | `https://api.lever.co/v0/postings/{co}/{id}?mode=json` |
| `{co}.smartrecruiters.com/...` | `https://api.smartrecruiters.com/v1/companies/{co}/postings` |
| Workday `*.myworkdayjobs.com/...` | `…/wday/cxs/{tenant}/{site}/jobs` (POST) — or mark JD-vet-deferred if awkward |

**Deterministic liveness (preferred for Greenhouse/Ashby/Lever):** rather than eyeballing a fetch, use the client — it returns `{"live": true|false}` by checking the board's current listing:
```bash
python3 tools/ats-search.py liveness greenhouse {slug} {job-id}
```
**Liveness gate:** `live:false` (or a JSON-API 404 for the ATSes not in the client) → the role is **CLOSED**; drop it (log under Skipped/closed). Live → use its content as the JD.
**Fallback when no JSON API resolves (or it's thin):** use the **WebSearch result snippet** from Step 3 to score a *preliminary* tier, and tag the queue row `JD-vet deferred` — do NOT assign a confident Tier 1 off a snippet alone. Never assign any tier to a role you could not confirm is live.

Then score the live JD using `priorities.md` **in order**:
1. **Hard filters** (gate → Skip): Discipline = Product-PM only (drop Program/Project/TPM/PMM), Seniority Senior+, US-based, not an anti-pattern.
2. **Layer 3 tier:** Ideal × Demonstrated → Tier 1 / 2 / 3-Skip / Skip.
3. **Layer 4 score:** 0–100 (apply the location penalty + standing weight adjustments from `priorities.md`).

Cap total JD fetches across Steps 3, 4, 6 at ~15/run. If you hit the cap, score what you have and note the rest as "not yet JD-vetted" candidates for next run.

## Step 7 — Write vetted rows to queue.md

Append **Tier-1 and Tier-2** rows (target 3–5 total; don't pad — quality over count, per the standing rule) into the correct tier section of `queue.md`, sorted by Rank descending, using the exact column format:

```
| ★ | Company | Role | Location | Seniority | Posted | URL | Pulled | Rank | Why | Source |
```

- `★` blank (you star; or the auto-draft in Step 8 implies a soft-star — leave the column blank but the tracker row records the draft).
- `Pulled` = today.
- `Rank` = Layer-4 score; `Why` = `Tier {N} (source-run {today})`: matched Ideal band + Demonstrated domain + top score driver + any location penalty.
- `Source` = one of `source-gmail`, `source-web`, `source-ats` (the channel it came from). Add these three to the `queue.md` Source-tag legend if not present.

Tier-3-Skip and Skip candidates: log a one-line note in the run log (Step 10), do NOT add to queue.

## Step 7.5 — Daily apply-slate (prioritize the FULL queue → today's top 3)

The whole point of "always something in the pipeline": each run, decide **the 3 roles to apply to today** by ranking the *entire actionable queue* — newly sourced rows **plus everything already standing** — not just this run's finds. (As the standing queue depletes over time, the slate naturally fills more from fresh daily finds — same logic, no special-casing.)

1. **Build the actionable set:** all Tier 1 + Tier 2 rows in `queue.md` that are NOT already in `applications/tracker.md` (any status) and NOT marked closed/skip. Exclude rows tagged `JD-vet deferred` until vetted (or vet them now if cheap via the Step 6 JSON API).
2. **Liveness-gate the top contenders:** before a row can make the slate, confirm it's live via its ATS JSON API (Step 6 table). A 404 → mark the row `❌ CLOSED — verified {today}` in `queue.md` and skip it. (This catches stale standing rows.)
3. **Rank for the day** (tie-break order): (a) Tier (1 before 2), then (b) Rank score, then (c) **warm-path actionability** — a row whose company has a contact/referral path (check `networking/warm-intros.md` / existing tracker contacts) ranks above a cold one (warm applies convert better), then (d) **freshness** (sourced this week), then (e) not-recently-passed-over.
4. **Pick the top 3.** Mark them `★` in `queue.md` (reuses the existing `★ → /job-search-draft consumes` machinery). Fewer than 3 if the actionable set is genuinely thin — don't pad.
5. **Record the slate** in the run log (Step 10) as "Today's apply slate (top 3)" with each row's 1-line why + warm-path note.

In interactive mode, show the 3 and let the user confirm / swap before drafting. In `--headless`, star the top 3 and proceed to draft them.

## Step 8 — Draft today's slate (skip if --no-draft)

Draft the `★` rows from the Step 7.5 slate (default up to **3**; override with `--max-draft=N`), Tier 1 first. For each, run the **resume sub-pipeline documented in `job-search-draft.md` §3b** headlessly: select bullets from `resume-master.md` → write the per-role markdown → render via `${JOBSEARCH_DIR}/_tools/render-resume.sh` → run the **Judge** (`.claude/skill-modules/resume-judge.md`, §3b.8) → rewrite FAILs → re-render (≤2 iterations). It enforces the same authoring rules + Judge gate as the interactive draft. Work one role at a time with this JD context:

```
{ slug: "<company-role-slug>", company: "<Company>", role: "<Role>", jdText: "<the fetched JD>" }
```

Then, for each drafted role:
- Write the cover letter following `job-search-draft.md` §3c (positioning A–I opener mapping; authoring rules). **Cover letters are PDF-only:** author `cover-letters/<slug>.md` (transient), then `render-cover.sh <slug>.md && rm <slug>.md` — keep only `<slug>.pdf` (letterhead is email + LinkedIn, NO phone).
- **Mark the queue row `✎ DRAFTED` — do NOT create a tracker row, do NOT remove the row from `queue.md`.** Per the tracking model (`docs/PRD.md` §4 + `job-search-draft.md` §3g), a drafted-but-not-applied role stays in the queue; the tracker only ever holds roles actually applied to. Edit the role's `queue.md` **Why** cell to append: `✎ DRAFTED {today} — resume{+cover} staged (resume/<slug>.*); judge {scorecard}`. The tracker row is created later by `/job-search-track applied` when the user applies.

Do NOT submit anything anywhere. Materials are staged; the user reviews, applies, and then runs `/job-search-track applied`.

## Step 9 — Flag Chrome-gated follow-ups

For each row drafted in Step 8, append a TODO to `${JOBSEARCH_DIR}/todos.md` (or the run log if todos.md format is unclear):
- `[ ] {Company} {Role}: refresh warm-intro contacts + LinkedIn save (interactive /job-search-pull or /job-search-draft) — auto-drafted {today}`

This is how the headless run hands the Chrome-only work back to an interactive session.

## Step 10 — Append a run log to saved-jobs-raw.md

Append (never edit prior sections):

```markdown
## Discover run — {YYYY-MM-DD HH:MM} (headless)

Channels: Gmail digests ({N_gmail}), WebSearch ({N_web}), ATS sweep ({N_ats})
Candidates after dedupe: {N}
Scored: T1={n1} / T2={n2} / T3-Skip={n3} / Skip={n_sk}
Written to queue: {K} rows (Tier 1/2 only)
Today's apply slate (top 3, ranked across the FULL queue): 1) {Co — Role} ({why + warm-path}) · 2) … · 3) …
Auto-drafted: {list of company/role} ({M} resumes + covers staged → queue `✎ DRAFTED`)
Closed-on-liveness-check: {rows 404'd via ATS JSON API this run}
Chrome TODOs flagged: {M}
Skipped/JD-vet-deferred: {brief list}
```

This lets the next interactive `/job-search-pull` diff against it like any prior pull.

## Step 11 — Report

**If `--headless`:** print the Step-10 run-log block as the final output and stop (no question).

**If interactive:** print the run-log block, lead with **Today's apply slate (top 3)** + each row's 1-line why + warm-path, then "Confirm/swap the 3 → I'll draft them" (or, if `--no-draft`, "starred in queue.md; run `/job-search-draft` or `/job-search-discover --max-draft=3` to stage materials"). After drafting: "Review drafts in job-search/resume/ + cover-letters/, then refresh contacts in an interactive pull/draft."

## Anti-automation / safety rules

- ≤15 JD `WebFetch` calls per run (across Steps 3/4/6); ≤8 company ATS sweeps; ~6–8 WebSearch queries.
- Never call any `mcp__chrome-devtools__*` or `mcp__Claude_in_Chrome__*` tool. If tempted, log a TODO instead.
- Never submit an application. Never send an email or message. Staging only.
- Don't pad the queue to hit 5 — honest tier counts (the no-padding rule from `priorities.md`).
- Respect all resume authoring rules via the draft sub-pipeline + `resume-judge` (no level/promotion, headline impact metric never the lede, gloss internal product names, layman test).

## Weekly learning + reflect (run on demand with `--learn`)

Periodically (e.g. weekly, or whenever you've accumulated outcomes), run with `--learn` to do the two-sided, outcome-weighted update: read `tracker.md` outcomes + queue saves, and update **both** `priorities.md` (observed-patterns/standing-weights) **and** `discovery.md` (query set). All rejections count as one equal negative signal — do NOT tier auto- vs human- vs stage-of-rejection. Then run the bounded **reflect**: propose net-new queries into `discovery.md` → `## Proposed queries (pending approval)` (never auto-applied). Log every change in `priorities.md` → Feedback log. Guardrails: ≥2 data points; never overwrite `priorities.md` Current focus.

## Edge cases

- **Gmail MCP unavailable** (headless/cron auth gap): skip Step 2, lean on WebSearch (Steps 3–4), and note "Gmail channel unavailable this run" in the log. Don't fail the run.
- **Zero new candidates after dedupe:** write no queue rows, still append a run log (`0 new`), still report. A thin day is fine — don't pad.
- **The draft sub-pipeline fails judge twice on a role:** log it honestly in the queue row Why (`auto-draft failed judge — needs manual draft`), leave the queue row in place (un-`✎ DRAFTED`), move to the next.
- **Candidate JD unfetchable (403/SPA):** mark it "JD-vet deferred (unfetchable headless)" in the log; it'll be re-tried interactively.
