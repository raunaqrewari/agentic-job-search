---
description: Generate interview prep for a specific role — pulls JD, company research, behavioral story matches, product-sense exercise, and questions to ask. Triggered manually or auto-flagged from the morning brief when tracker status moves to `screen` or `onsite`.
---

You are running `/job-search prep` — the interview prep generator. Today's date is in your system context.

This command runs **interactively**. Chrome MCP use is **optional** (only for JD refetch + company news scrape). If Chrome is unavailable, fall back to local data.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before anything. Every path below is written relative to them.

## Invocation

`/job-search prep "Company / Role" [--round screen|onsite|hm|product|exec|behavioral] [--no-chrome]`

- **Default round** is inferred from tracker status: `screen` if status is `screen`, `onsite` if status is `onsite`.
- `--no-chrome` → skip the Chrome steps (work from local data only).
- If the prep file for this Company+round already exists, append a new dated section rather than overwriting.

## Step 1 — Resolve the target

Read `${JOBSEARCH_DIR}/applications/tracker.md`.

Match the `Company / Role` argument against rows (case-insensitive substring on Company first, then Role). If multiple match, list them and ask the user which one. If zero match, stop: *"No tracker row matches '{arg}'. Add the row or fix the spelling."*

Extract from the matched row:
- Company, Role, Status, URL (in Notes or a separate column if present), Contact, any notes.

Compute the company-slug = `Company` lowercased with non-alphanumerics replaced by `-`.

## Step 2 — Read inputs in parallel

In one batched tool call:

1. `${WORKHISTORY_DIR}/synthesis/positioning.md` — **especially the `## About Me` section** (the canonical 30s/60s/90s self-intro + the per-role customization note) and the positioning statements.
2. `${WORKHISTORY_DIR}/synthesis/peer-quotes.md` (if exists)
3. `${WORKHISTORY_DIR}/chapters/` overview (your primary-tenure overview chapter)
4. `${WORKHISTORY_DIR}/career-timeline.md`
5. `${JOBSEARCH_DIR}/priorities.md`
6. `${JOBSEARCH_DIR}/resume/<company-slug>-*.md` (if exists)
7. `${JOBSEARCH_DIR}/cover-letters/<company-slug>-*.md` (if exists)
8. `${JOBSEARCH_DIR}/companies/<company-slug>.md` (if exists)

And list + read for deployable stories:
9. `${WORKHISTORY_DIR}/stories/` (read `README.md` first — its coverage table is the canonical story→competency map — then read the matched story files)

The resume + cover (from the draft flow) are the existing tailoring decisions for this role — reuse the positioning choice and chapter selection.

### Standard vs. custom — the layering rule

The prep doc has two kinds of content. **Don't regenerate the standard parts — pull them by reference and lightly tailor:**

| Layer | Source (pull, don't re-derive) | How much to customize |
|---|---|---|
| **About Me / pitch** | `synthesis/positioning.md` `## About Me` (30/60/90s) | Swap the proudest-work anchor per the role note; keep the level/metric-framing rules |
| **STAR shortlist** | `stories/README.md` coverage table + the 3 best-matched story files | Pick the 3 that match *this* JD; recap is standard |
| **Concepts to review** | your interview-prep reference notes (e.g. `interview-prep/essentials.md`, `talking-points.md`) | Select the 3-5 relevant to this JD; link, don't restate |
| **Company + role-work context** | web research (WebSearch/WebFetch) on the company + the role | Per-company custom, but a standard *shape* (see Step 5.5) |
| **Overlap map (drill vs. learn)** | corpus × the company/role research | Per-company custom; standard *shape*; tags the mock-interview axes to drill/learn |
| **Company JD fit / role-at-a-glance** | this run (JD + company research) | Fully custom |
| **Product / exec case prep** | this run | Fully custom |
| **Questions to ask / things to know / pre-call checklist** | this run | Fully custom |

Mark each section in the generated doc as **[standard — pulled]** or **[custom — this role]** so re-prep is fast and the reusable spine is obvious.

## Step 3 — JD refresh (Chrome, skip if `--no-chrome` or no URL)

If URL exists and Chrome is connected:

1. Pre-flight Chrome (same pattern as the pull module's Chrome step).
2. Navigate to the role URL.
3. `read_page filter=interactive depth=20` + screenshot. Extract the JD text from the screenshot (the JD is rendered visibly; the accessibility tree is unreliable here).
4. Save the raw JD to `${JOBSEARCH_DIR}/companies/<company-slug>-jd.md` (append-only with date — JD text can change).

If Chrome unavailable or URL missing: skip; work from the resume/cover-letter context.

## Step 4 — Company research (Chrome, skip if `--no-chrome`)

If Chrome is connected:

1. Navigate to `https://www.linkedin.com/company/<company-slug>/posts/`.
2. Screenshot the first viewport. Capture the 3 most recent posts (date + summary).
3. Optionally navigate to `https://www.linkedin.com/company/<company-slug>/about/` for company description, size, industry.

Save to `${JOBSEARCH_DIR}/companies/<company-slug>.md` (create if missing; otherwise append a dated `## Research — {date}` section).

This step is bounded: ≤2 pages per company per prep run. Don't over-scrape.

## Step 5 — Match behavioral stories to JD

Start from the coverage table in `${WORKHISTORY_DIR}/stories/README.md` (the canonical story→competency map), then read the candidate story files in `${WORKHISTORY_DIR}/stories/`. For each, identify which JD signals it addresses (e.g., "ambiguity," "0-to-1," "AI launch," "stakeholder management").

Pick the **top 3 stories** that pair best with this role's JD. Note any gap: if the JD emphasizes a competency with no `✅ deployable` story in the coverage table, flag it.

## Step 5.5 — Company + role-work context + overlap map (standard sections)

Produce two reusable sections. A small **fan-out workflow** works well here (research the company + the role in parallel, then synthesize the overlap against the corpus), but plain sequential WebSearch/WebFetch is fine for a quick prep.

1. **Company + role-work context** — WebSearch/WebFetch the company (no Chrome needed): what it sells (product pillars), business model, **where the JD's specific product area + its core mechanic fit** (the cost driver / key lever for that surface), recent strategic direction, and the competitive frame. Plus what a PM *at this level* owns and is evaluated on. Distill to ~250 words; flag any unverified figure.
2. **Overlap map — drill vs. learn** — map the corpus (`positioning.md` incl. About Me + statements, `stories/README.md`, your master bullet bank, evidence-by-axis notes, relevant chapters) against the role into three buckets:
   - **DIRECT (drill — strong, go deeper):** clean matches. Each tagged with the mock-interview axis/competency to drill (e.g. "drill {axis.competency} via {interviewer}").
   - **TANGENTIAL (bridge carefully):** adjacent; name the gap to acknowledge. Each tagged with a mock move.
   - **GAPS (study before the loop):** little/no evidence; each with a learn-move + honest framing.
   This section is the **bridge into `/mock-interview` targeting** — be honest, do not inflate overlap. For a warm/early call it's the multi-week prep plan, not all needed for the first conversation.

## Step 6 — Generate the prep doc

Path: `${JOBSEARCH_DIR}/interview-prep/prep-docs/<company-slug>-<role-slug>-<round>.md`

(The `prep-docs/` subfolder keeps per-interview docs separate from the standard reference material in `interview-prep/`. Cross-reference links from inside a prep doc therefore use `../` for sibling reference files — e.g. `../frameworks-and-questions.md` — and `../../../work-history/...` for the corpus.)

```markdown
# Interview Prep — {Company} ({Role}) — {round}

> Generated {YYYY-MM-DD}. Round: {round}. Tracker status: {status}.
> JD source: {URL or "local resume/cover only"}. Company research: {companies/<slug>.md or "none"}.

**Cross-references** (drill material that complements this role-specific prep):
- General frameworks + question bank: [`interview-prep/frameworks-and-questions.md`](frameworks-and-questions.md)
- Domain essentials (for AI-adjacent or specialized roles): [`interview-prep/essentials.md`](essentials.md)
- Practice log + self-review rubric: [`interview-prep/practice-log.md`](practice-log.md)
- Curriculum overview (foundation + mock cadence): [`interview-prep/curriculum.md`](curriculum.md)

## Role at a glance  _[custom — this role]_
- **Team / org:** {from JD}
- **What they want:** {3 bullets — primary responsibilities and required experience}
- **Reading-between-the-lines signals:** {2 bullets — what the JD's tone or unusual emphasis implies; e.g., "phrase 'wear many hats' suggests under-resourced team; ask about PM-to-eng ratio"}

## What {Company} does + what a PM does there  _[standard — company/role context; from Step 5.5 research]_
- **The company (1-liner):** {what they sell, scale, business model}
- **{The JD's product area} — the crux:** {the core mechanic of this role's surface + why it matters; e.g. the cost driver, the key lever}
- **Competitive frame:** {1-2 rivals attacking this product line + the defensible answer — a "did my homework" signal}
- **{Level} + how they're evaluated:** {what this PM level owns; the 3-5 things the loop evaluates}
- _Flag any unverified figure._

## Your pitch  _[standard — pulled from `synthesis/positioning.md` `## About Me`, customized]_
Pull the canonical self-intro verbatim from the `## About Me` section, then apply the per-role customization note there (swap the proudest-work anchor to match this JD; convey scope not level; lead small-N metrics with % of population).

**30-second version** (recruiter / warm-call open):
> {About-Me 30-sec, anchor swapped to this role's domain.}

**60-second version** (recruiter screen):
> {About-Me 60-sec, anchor swapped.}

**2-minute version** (HM "walk me through your background"):
> {About-Me 90-sec, anchor swapped + 1 why-this-company-now line.}

**"Why {Company}?"** (always asked):  _[custom — this role]_
> {2 sentences. Lean on `priorities.md` Current focus + something specific from company research / recent posts.}

## STAR stories ready to deploy  _[standard — from `stories/README.md` coverage table]_

### Story 1 — {title} ({stories/NN-...md})
**When to use:** {competency this addresses}
**S/T/A/R recap:** {3–5 bullets, deployable in 90 sec}

### Story 2 — {title}
...

### Story 3 — {title}
...

### Gap flag
{If JD emphasizes a competency you lack a story for: "JD calls for X; closest stories are Y and Z but neither lands directly. Either skip the topic or improvise from the {relevant chapter} timeline. Best long-term fix: write a new STAR for X this week — log in work-history/career-timeline.md."}

## Concepts to keep top of mind  _[standard — selected from your `essentials.md` + `talking-points.md`]_

Pick the 3–5 concepts/talking-points this specific JD will probe; link, don't restate. For each: the one-line position + where the deployable version lives.
- {Concept 1} — {1-line position} → [`talking-points.md` §{x}] or [`essentials.md` §{y}]
- {Concept 2} — ...
- {Concept 3} — ...

(For an AI role: evals-as-spec, tool-grounding/RAG, agent orchestration, where-not-to-trust-the-model. For a data/reporting role: metric definition + data trust, self-serve vs. curated, source-of-truth consolidation. Select to the JD.)

## Product sense / case prep ({round == product or onsite})  _[custom — this role]_

**Likely product to discuss:** {Company's main product or the area the role owns}

**3 framings to be ready for:**
1. "Design an X for {Company}" — frame: who is the user, what's the JTBD, what are the constraints, what would v1 look like
2. "What would you improve about {product}?" — frame: what metric is broken / underperforming, what hypothesis, what experiment
3. "How would you measure {feature}?" — frame: north star, input metrics, leading indicators, guardrails

**Anchor moves from your toolkit:**
- JTBD probing (pull supporting peer quotes from `peer-quotes.md` as evidence if asked why)
- Structure-from-chaos framing (cite peer quotes if asked for examples)
- Numerical impact, framed per your rules: lead with **% of population** and **named outcomes** (products shipped, eval cases built). Keep any large dollar figure as a backable follow-up, not the lead.

## Execution prep ({round == exec or onsite})  _[custom — this role]_

**Anticipated questions + your answers in 1–2 lines each:**

- *"Walk me through how you'd run the first 90 days here."*
  > {Frame: stakeholder map → JTBD discovery → first decision → first ship.}
- *"How do you prioritize when everything is urgent?"*
  > {Frame: pull a real example from your timeline where you juggled multiple workstreams — name the exact criteria you used.}
- *"Tell me about a launch that went wrong."*
  > {Pick one; ready honest answer + what changed.}

## Questions to ask them  _[custom — this role]_

Pick 5 — 3 you'd ask anyone, 2 specific to this role's signals.

**Generic strong:**
1. What's the riskiest assumption you're making about this product right now?
2. Six months in, what does success look like? Twelve months?
3. What did the last person in this role do that you wish they'd done differently?

**Role-specific** (based on JD signals — Step 6 surfaces these):
4. {Specific question pulled from a JD ambiguity or company-research signal}
5. {Specific question}

## Things to know (factual)  _[custom — this role]_

- **Company size / stage:** {from research}
- **Recent news:** {3 bullets from company posts research, most recent first}
- **Reporting line:** {if known from contact or JD; else "unknown — ask in screen"}
- **Comp band signal:** {if available}

## Overlap map — drill vs. learn (feeds `/mock-interview`)  _[standard — from Step 5.5; strategic prep, not all needed for the first call]_

### 1. DIRECT OVERLAP — DRILL (already strong, go deeper)
{4-6 clean matches; each cites the specific story/chapter/artifact + ends with "Mock: drill {axis.competency} via {interviewer}"}

### 2. TANGENTIAL OVERLAP — BRIDGE CAREFULLY (name the gap)
{3-5 adjacent items; each names the gap to acknowledge + a mock move}

### 3. GAPS TO LEARN (study before the loop)
{3-5 items with little/no evidence; each with a learn-move + honest framing}

## Pre-call checklist (1 hour before)
- [ ] Re-read this prep doc (15 min)
- [ ] Re-read the JD (10 min)
- [ ] Re-read the top STAR story for the round (5 min)
- [ ] 5-min walk; water; check audio
- [ ] Have notebook + the 5 questions written down
```

## Step 7 — Update tracker

Append to the tracker row's Notes column: `prep: interview-prep/prep-docs/<slug>-<round>.md`. Don't change status (status changes are user-driven post-interview).

## Step 8 — Report back

```
✓ Prep generated — {Company} ({Role}) — {round}

  prep doc:    job-search/interview-prep/prep-docs/<slug>-<round>.md
  {if Chrome ran:}
  jd snapshot: job-search/companies/<slug>-jd.md ({fresh / unchanged from prior})
  research:    job-search/companies/<slug>.md (updated)
  STAR stories matched: {3 names}
  {if gap flag:}
  ⚠️ JD emphasizes {competency}; no strong story available. {recommendation}

Review the prep doc before the call. Re-run with --round={different} if you have another interview in this pipeline.
```

## Edge cases

- **No tracker row matches:** stop with helpful error (Step 1).
- **Chrome down + no local data:** generate the prep doc from positioning.md + stories alone. Mark every section reliant on JD content with `_JD not available — fill in manually._`.
- **`stories/` has fewer than 3 deployable stories:** use what's there, flag the gap loudly. This is a real bottleneck and should keep being surfaced.
- **Re-running for same Company + round:** append a `## Re-prep — {date}` section to the existing file rather than overwriting; preserves the original prep as a reference.
- **Prep for a round-type you haven't done at this company yet:** create a new file with the round suffix; one company can have multiple prep files (e.g., `acme-pm-api-growth-screen.md`, `acme-pm-api-growth-onsite.md`).

---

## Final step — Field-notes trigger check

Before returning, run the canonical field-notes trigger procedure documented at `${JOBSEARCH_DIR}/field-notes.md` → "How modules invoke the trigger system".

In short: check the trigger conditions; if any fired clearly, pre-draft the entry, ask the user the 60-sec-pitch question, append (or log to Skipped pauses on `skip` reply). Single ask per run, max. Never blocks the main work — this is the very last step after the run summary is delivered.
