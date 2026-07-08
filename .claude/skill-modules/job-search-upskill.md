---
description: The growth loop. Aggregates the roles you're pursuing (queue + tracker) against your evidence bank + competency map to find your highest-leverage skill gaps, then produces a heatmap + a prioritized learning plan with web-searched resources and a study order. Aggregate mode (all tracked roles) or targeted (one role/JD). Turns "I keep seeing this requirement I don't have" and "I didn't advance" into a concrete plan.
---

You are running `/job-search-upskill` — the **skill-gap → learning-plan** engine. Today's date is in your system context.

This closes the loop the rest of the system leaves open: discovery/ranking/tailoring tell you *which roles fit and how to present what you have*; this tells you *what to go learn so more roles fit and you convert more of them*. It is honest — it names gaps against real JD demand and your real bank, never inflates coverage, and never invents a requirement.

## Step 0 — Load config
Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json`. If missing, tell the user to run `./setup.sh` and stop.

## Modes
Check `$ARGUMENTS`:
- **(no arg) → aggregate mode:** analyse every role you're pursuing across `queue.md` + `applications/tracker.md`.
- **`--role "Company / Role"` → targeted mode:** just that role (match against tracker/queue; read its JD from `companies/<slug>*.md` if saved).
- **`<URL>` → targeted mode:** WebFetch the posting and analyse that single JD.
- **`--top N`** → how many gaps to plan for (default 5).

## Step 1 — Read inputs (parallel batch)
1. `${JOBSEARCH_DIR}/queue.md` + `${JOBSEARCH_DIR}/applications/tracker.md` — the roles you're pursuing + their **outcomes** (status: applied/screen/onsite/offer/rejected). Outcome matters: a role you *didn't advance in* exposed a gap more than one you never applied to.
2. Any saved JDs: `${JOBSEARCH_DIR}/companies/*.md` (JD text per role, where captured).
3. `${JOBSEARCH_DIR}/interview-prep/competency-map.md` — the competency taxonomy + weights + your current coverage. This is the SSOT for "what a strong candidate in your target needs" and where you stand.
4. Your demonstrated skills/evidence: `${WORKHISTORY_DIR}/resume-master.md` (Skills bank + bullets), `${WORKHISTORY_DIR}/synthesis/positioning.md` (demonstrated domains), `${WORKHISTORY_DIR}/stories/README.md` (coverage).
5. The most recent prior report, if any: `${JOBSEARCH_DIR}/upskill/report-*.md` (for the progress diff in Step 5).

## Step 2 — Extract demanded skills, per role
For each in-scope role, pull the **required + preferred** skills/tools/competencies from its JD (or, if no JD text is saved, from the role title + queue "Why" + the competency map's phrase-matches). Normalise to the competency map's vocabulary where possible (e.g. "LLM evaluation", "experimentation/A-B", "stakeholder management") so demand aggregates cleanly. Tag each demanded skill `required` vs `preferred`.

## Step 3 — Score each candidate's coverage (honest)
For every demanded skill, classify the candidate's current standing from the bank + competency map:
- **have** — a real bullet/story/coverage row demonstrates it.
- **partial** — adjacent evidence, or a competency-map row marked partial / `🟡`.
- **gap** — no evidence in the bank; competency-map row empty or `[NEED]`.
Never mark `have` without a traceable bullet/story — this is the same honesty bar as the resume Judge.

## Step 4 — Weight the gaps (what to learn first)
Priority score per gap = **demand × winnability × recency**:
- **demand:** how many in-scope roles require it (required counts 2×, preferred 1×). A gap blocking many target roles ranks high.
- **outcome signal:** if roles demanding it are in the tracker as `rejected`/didn't-advance, weight it up (it may be why). If they're higher-tier (Tier 1) roles, weight up.
- **learnability:** flag whether it's *learnable soon* (a tool/framework/cert) vs *slow* (years of a domain). Fast+high-demand gaps are the highest leverage; slow+high-demand gaps become a strategic note (consider adjacent roles), not a study task.
- A gap that appears in only one exploratory Tier-3 role is low priority — say so.

## Step 5 — Write the report
Path: `${JOBSEARCH_DIR}/upskill/report-{YYYY-MM-DD}.md` (create `upskill/` if absent).

```markdown
# Upskill report — {date} ({aggregate | targeted: Company/Role})

Roles analysed: {N} ({from queue}, {from tracker}) · JDs read: {M}

## Skill-gap heatmap
| Skill / competency | Demand (roles) | Req/Pref | Your coverage | Priority |
|---|---|---|---|---|
| {skill} | {n}/{N} | required | gap | 🔴 high |
| {skill} | {n}/{N} | preferred | partial | 🟡 med |
| ... (sorted by priority) |

## Learning plan (top {N})
For each: **why** (which roles + weight), **what to learn**, **resources** (web-searched — a course/doc/practice repo with a link), **est. effort**, and the **competency-map row** it moves.
1. **{skill}** — 🔴 blocks {n} Tier-1 roles ({companies}).
   - Learn: {concrete scope — not "learn ML", but "build + ship one RAG eval with groundedness scoring"}.
   - Resources: {web-searched: name + URL} · {name + URL}
   - Effort: {~hours/weeks} · Moves competency-map row {ID} gap → partial.
2. ...

## Recommended study order
{A sequenced path — dependencies first, quick high-demand wins early, one slow strategic item flagged separately.}

## Strategic notes
- **Blocked-on-slow-gap roles:** {roles that need a gap you can't close fast} → consider {adjacent role type} meanwhile.
- **Fastest fit-unlock:** learning {skill} alone would newly-qualify you for {n} queued roles.

## Progress since {last report date, if any}
{Gaps closed / moved to partial since the last report; new gaps that appeared as you added target roles.}
```

Use **WebSearch/WebFetch** to find current, concrete resources per top gap (official docs, a well-regarded course, a hands-on repo/tutorial). Prefer *doing* resources (build X) over passive ones. Cap ~2 searches per gap; don't pad.

## Step 6 — Report back + hand off
Print the heatmap + top-3 plan inline, then the hand-offs:
- **Drill it:** the gaps that are really *delivery* not knowledge → `/mock-interview {axis.competency}` to rehearse.
- **Re-tier:** if a hard slow-gap blocks a whole band of roles, note it for `priorities.md` (you may be over-indexing on roles you can't win yet — the same can-I-win logic the ranker uses).
- **Mark the map:** optionally update `competency-map.md` coverage as you complete items (this is what makes the *next* report show progress).

## Honesty rules
- Every "have"/"partial" traces to a real bullet/story/coverage row. No inflated coverage.
- Never invent a JD requirement; if JD text isn't available for a role, say the demand for it is title-inferred (lower confidence).
- Resources must be real, currently-live links (you searched them this run) — never fabricate a URL.

## Edge cases
- **Empty queue + tracker:** nothing to aggregate — tell the user to run `/job-search-discover` first, or pass `--role`/a URL.
- **No competency map (deleted):** fall back to the JD demand vs the resume-master Skills bank; note the map is missing.
- **No saved JDs:** demand is title-inferred; flag lower confidence and suggest saving JDs (they're captured by `/job-search-prep` / `/job-search-draft`).
