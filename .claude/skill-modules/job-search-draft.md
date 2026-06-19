---
description: The tailor stage. For the top highest-priority roles in queue.md, generate 4 artifacts each — tailored resume (behind the Judge gate), cover letter, contacts list, and personalized outreach. Marks each queue row `✎ DRAFTED` in the same turn (no tracker row until you apply via /job-search-track).
---

You are running the `/job-search-draft` module — the materials drafter. Today's date is in your system context.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` before anything. (`config.json` sits at the repo root; copy it from `config.example.json` if it doesn't exist yet. `paths.jobsearch_dir` → `${JOBSEARCH_DIR}`, `paths.workhistory_dir` → `${WORKHISTORY_DIR}`.) Every path below is written relative to those two variables — never hard-code an absolute path.

This command runs **interactively**. It consumes from `queue.md` and produces materials by reading `${WORKHISTORY_DIR}/`, `priorities.md`, and `networking/warm-intros.md`.

It uses Chrome (chrome-devtools MCP) **once per session** to refresh DM-history data, and **once per role** to top up company-specific mutual coverage when `warm-intros.md` is sparse. Same anti-bot constraints as `/job-search-pull` apply (≥2s between LinkedIn navs, ≤5 navigations per role for contact discovery). Pass `--no-chrome` to skip Chrome entirely and rely only on `warm-intros.md`.

## Contract — invariants you MUST maintain

1. **No artifact set without a `✎ DRAFTED` queue annotation.** Every (resume + cover + contacts + outreach) bundle MUST be paired with a `✎ DRAFTED` mark on its `queue.md` row in the same turn (Step 3g). Do NOT create a tracker row at draft time — that happens on `/job-search-track applied`. If you can't annotate the queue row, don't write the bundle.
2. **Read-only on work-history.** Never edit anything under `${WORKHISTORY_DIR}/`.
3. **One role at a time.** Process sequentially, not in parallel. Checkpoint after each: ask *"continue to next?"* before proceeding.
4. **No resume is "done" until the Judge has run.** Step 3b.8 (Judge pass via `resume-judge.md`) MUST execute for every resume; its **scorecard MUST appear in the per-role report (3i) AND be persisted to `resume/<slug>-judge.md`**. If the scorecard is absent, the role is not complete — go back and run it. This is the standout gate; it is not optional and is not gated by any flag.

## Flags

Check `$ARGUMENTS`:
- No flag (default) → pick top **5** highest-priority queue rows (using rank if set, else score on the fly against `priorities.md`).
- `--starred` → only process rows in `queue.md` with `★` set.
- `--role "Company / Role"` → just that one row, even if not starred.
- `--top N` → top N instead of 5 (e.g., `--top 3`).
- `--no-cover` → skip cover letters (default: include them).
- `--no-chrome` → skip the Chrome-based contact discovery (Step 2.5 + per-role refresh). Falls back to whatever's already in `warm-intros.md`. Use this if Chrome isn't running with `--remote-debugging-port=9222`, or for fully-offline sessions.

## Step 1 — Pick the rows to process

Read `${JOBSEARCH_DIR}/queue.md`.

- `--role` filter → that one row.
- `--starred` → all `★` rows in order.
- Default: score each row using `priorities.md` — hard filters (gate) → Layer 3 tier → Layer 4 0–100 rank score. If `Rank` is already set, use it; else score from Company + Role + Location alone. Pick **by tier first, then score**, and **match effort to the Layer-4 "Effort allocation" table** (Tier 1 & ≥80 = full tailoring; Tier 2 or Tier 1 <65 = easy-apply/flagship unless a warm path exists). Take the top 5.

If zero rows match: stop. Tell user *"No rows to draft. Either run /job-search-pull, mark ★ on some queue rows, or pass --role."*

Show the user the list:
> *"Will draft N roles (top by priority score):"*
> *1. {Company} — {Role} (Tier {T} · score {N}/100 — {1-line why})*
> *...*
> *"Proceeding role by role. Confirm to start with #1. (y / 'skip N' to drop one)"*

Wait for confirmation. Honor skips.

## Step 2 — Read shared inputs once (in parallel)

In one batched tool call, read these once for the whole session:

1. **`${WORKHISTORY_DIR}/resume-master.md`** — the bullet bank, skills bank, contact, education. The primary source for resume rendering (replaces ad-hoc Layer 2 extraction).
1a. **`${WORKHISTORY_DIR}/seed.md`** — the onboarding seed (career skeleton + raw wins + positioning sentence + the candidate's real name/city/email if present). **Cold-start fallback:** when `resume-master.md` is still the scaffolded example (no real bullets yet — the candidate hasn't run `/job-search-intake` or any `/mock-interview` yet), draw the resume's raw material and contact facts from `seed.md` instead, and flag everything not covered as `[NEED]`. Never fabricate a city/tenure/date that's in neither `resume-master.md` nor `seed.md` — if it's absent, write `[NEED: …]`. (Best path for a real bank: run `/job-search-intake` on existing docs first.)
2. `${WORKHISTORY_DIR}/career-timeline.md`
3. `${WORKHISTORY_DIR}/synthesis/positioning.md` — positioning statements A–H (SSOT for positioning; openers + cover framings).
4. `${WORKHISTORY_DIR}/synthesis/peer-quotes.md` — peer-quote pool (for reference asks / interview prep only; NEVER rendered into resume or cover — see authoring rules).
5. `${WORKHISTORY_DIR}/chapters/` — the per-chapter detail files (read on demand; see Step 3a).
6. `${JOBSEARCH_DIR}/priorities.md`
7. `${JOBSEARCH_DIR}/networking/warm-intros.md`

Layer 2 chapter files (`chapters/YYYY-*.md`) are only read on-demand if `resume-master.md` doesn't have enough bullets for the role's competency tags.

And list:
8. `${WORKHISTORY_DIR}/stories/` (filenames only)

The data-flow spec at `${WORKHISTORY_DIR}/README.md` is the contract.

## Step 2.5 — Snapshot DM history (once per session; skip if `--no-chrome`)

People you have an active LinkedIn DM thread with are the **warmest possible warm-intros** — they have an established relationship and a message in their inbox carries far more weight than a cold reach-out. Capture that list once at the start of the session.

1. Pre-flight Chrome with `mcp__chrome-devtools__list_pages` (same pattern as `/job-search-pull`). If it errors with "could not connect," stop and tell the user: *"Chrome isn't running with `--remote-debugging-port=9222`. Either start it or re-run with `--no-chrome`."*
2. Navigate to `https://www.linkedin.com/messaging/`.
3. `wait_for "Messaging"` + `take_snapshot`.
4. Extract the visible conversation list — each entry shows the contact's name, current title, and current company (where the platform surfaces it). Pull up to the first 50 conversations (one snapshot — don't scroll/paginate further; LinkedIn detection risk increases sharply once you do).
5. Build an in-session map: `{ person_name: { profile_url, current_title, current_company, last_message_excerpt? } }`. This is the **DM-history index** — used by Step 3d and Step 3e.
6. **Don't persist this** to disk anywhere outside the in-session memory unless the user asks. DM history is sensitive.

If the call returns fewer than 5 conversations or fails partway, note it: *"DM-history index is sparse — only N threads captured. Continuing without it."*

## Step 3 — Per role, in sequence

For each role:

### 3a. Classify and pick the positioning

Pick the **positioning statement (A–H)** and opener — see Step 3b.2 (the JD→letter mapping) and `synthesis/positioning.md` for the statements.

Pick which **career chapter** evidences this role best — chapters live under `${WORKHISTORY_DIR}/chapters/` and are tagged by theme in `resume-master.md`. Map the JD's primary domain to the chapter that best demonstrates it, e.g.:
- AI / agentic → the chapter where you shipped an AI/ML product
- Enterprise / 0-to-1 → the chapter where you owned a product from scratch or as sole PM
- Data / analytics → the chapter where you shipped an analytics/data-platform product
- **No peer quotes in the resume or cover** (authoring rule). Peer quotes (e.g. in `synthesis/peer-quotes.md`) are for reference asks / interview prep only — never rendered into first-person materials.

### 3b. Write the resume — select from resume-master, then render to DOCX

**Step 3b.1 — Read the JD** and extract:
- Required years of experience
- Required skills/tools (e.g., "Workday, Salesforce, Databricks")
- Required domain (AI, fintech, SMB, internal tools, etc.)
- Preferred experience patterns

**Step 3b.2 — Pick positioning.** Choose from the **A–H positioning statements in `synthesis/positioning.md`** (SSOT; also listed in `resume-master.md` → "Summary statement variants"). The JD's primary domain maps to a letter (your `positioning.md` documents the mapping). Illustrative pattern: AI / agentic / model PM → one statement; Enterprise / B2B SaaS / fintech → another; Analytics / data-platform → another; Internal-tools / productivity → another; Consumer SaaS / SMB → another; senior-IC / sole-PM / "owns the room" → another; founding-PM / first-PM / 0-to-1 / from-scratch / mid-flight rescue → another. (A step-change pitch statement can layer onto any of the above.) Maintain the actual A–H mapping in your own `positioning.md`.

**Step 3b.2a — Write the title band, Summary, and Areas of Expertise.** Follow `resume-master.md` (SSOT):
- **Title band + tagline:** `[optional "Senior"] {target_role} — {targeted role area}` + a ` | `-separated theme tagline, both tuned to this JD. The targeted-title band is the ONE place a seniority word may appear (it names the targeted role, not a past level — see authoring rules); never in the summary, headers, or bullets.
- **Summary:** pick the **hero arc** (1/2/3 from `positioning.md`), then write the **3-4 sentence** pitch per the "Summary formula" (who / what / 1-2 signature wins / where going). Tell the *story* — do NOT enumerate themes (the tagline + Areas of Expertise carry those). Render any signature habit in plain language ("the real problem to solve"), never in internal jargon.
- **Areas of Expertise:** ~5 bulleted rows of `**capability area** - concrete methods` (lead with your #1 capability, e.g. enterprise stakeholder leadership). A concrete capability map, NOT theme phrases that echo the Summary; exclude commodity skills and internal product names.
All hard constraints (no past level in body, no peer quotes, no single deprecated metric, "my org's first AI product" framing, etc.) live in the authoring-rules file you maintain — see `${WORKHISTORY_DIR}/resume-master.md` "Authoring rules" — and in the Summary formula. Don't restate, just comply.

**Step 3b.3 — Select bullets.** Follow the **`resume-master.md` → "Render-time selection algorithm"** (SSOT) — it owns the tag-filter, the discovery/delivery/leadership balance, the consumer-facing-surfacing rule, and the verbatim-bullet guardrail. Apply it against this JD's extracted tags/domain.

**Step 3b.4 — Build the Areas of Expertise map** from the `resume-master.md` Skills bank (the source pool): ~5 bulleted `capability area - concrete methods` rows matched to the JD, leading with stakeholder leadership. Concrete methods, not theme words; not a categorized dump (see resume-master "Areas of Expertise" spec).

**Step 3b.5 — Write the markdown file** to `${JOBSEARCH_DIR}/resume/<company-slug>-<role-slug>.md` using this strict ATS-clean template. Fill `{Your Name}`, the contact line, the experience headers, and the Education block from your `resume-master.md` SSOT — the structure below is the contract, the bracketed content is illustrative:

```markdown
# {Your Name}

{City, ST}  |  {your-email}  |  linkedin.com/in/{your-handle}

**{[optional "Senior"] {target_role} — targeted role area}**

{3 differentiated themes | separated by pipes | not repeating the title band}
{blank line above is required — without it the title band and tagline render as one run-on line. Default: Shipping Trustworthy AI Products | Product Strategy & Roadmap | Cross-Functional Stakeholder Leadership}

<!-- Draft generated {YYYY-MM-DD}. Arc: {1/2/3}. Positioning: {A/B/C/D/F/G/H/I}. Source role: {URL}. -->

## Summary

{<=3 sentences, ~45-60 words, per resume-master.md "Summary formula". S1 = identity anchor (no level). S2 = 1-2 NAMED products, each with a plain-language impact clause (what it does / who it helps / the outcome — use an adoption or hours-saved metric, NEVER a single deprecated spend figure). S3 = the #1 capability (cross-functional leadership / 0-to-1 in ambiguity). BAN: tenure-length / team-count / re-org framing; a generic forward-looking / AI-optimism close; any detail already carried by Experience; technical roots/schools UNLESS a direct differentiator for THIS role. ATS-clean: no em-dashes, no curly quotes, no arrows.}

## Areas of Expertise

- **{Capability area 1}** - {concrete methods/techniques}
- **{Capability area 2}** - {concrete methods/techniques}
- ... (~5 bulleted rows; lead with your #1 capability, e.g. "Cross-functional stakeholder alignment - aligning teams with conflicting priorities and bringing them along without authority; steering-committee facilitation; 0-to-1 through re-orgs". Use your own words, no coined jargon; describe seniority by the work ("conflicting priorities"), never by a level word.)

{This is a CONCRETE capability map (methods underneath each theme), NOT theme phrases that restate the Summary/tagline, and NOT a skill dump. Use a markdown list so rows render as distinct lines. Name concrete methods (e.g. multi-agent, tool-grounding, golden sets, LLM-as-judge, vendor-to-in-house migration). Tools ride in the last row. Exclude commodity skills (SQL alone) and internal product names. See resume-master "Areas of Expertise" spec.}

## Experience

### {target_role}, {Current Company} — {Group/Org}  |  {Start} - Present  |  {City, ST}

{Optional one-line org-context intro, ONLY if it adds value. BAN tenure-length / team-count / re-org framing ("four years / four teams / multiple re-orgs") — it reads as long-tenure-at-one-level and adds no signal. Prefer a value-adding domain line, e.g. "Built AI, analytics, and workflow products that internal operators depend on daily." NO level word; default to omitting if it would just restate the team sub-headers.}

#### {Most-recent team / product line}  |  {YYYY} - {YYYY}

{Expand: 4-6 bullets, each impact-first (layman test) and glossing the product on first mention. Lead each with what it does for users + the adoption/hours-saved impact, mechanism second. State sole-PM / autonomous scope as scope, never as a level.}

#### {Prior team / product line}  |  {YYYY} - {YYYY}

{Expand: 2-3 bullets — adoption/coverage deltas, framework wins, vendor deprecation, etc.}

#### {Earlier team / product line}  |  {YYYY} - {YYYY}

{Compress: 1-2 bullets — a fast-delivery win or an adopted-vision bullet.}

#### {Earliest team / product line}  |  {YYYY}

{Compress: 1 bullet — a divestment / resource-freeing / structural win.}

## Earlier Experience

- {Prior Company} ({dates}): {1 line}
- {Prior Company / acquisition} ({dates}): {1 line — carry an acquired company through to its acquirer; never leave an employment gap}
- {Internship roles}: {1 line — technical roots}

## Education

{University}
{MS, Field (track)}

{University}
{MS, Field}

{No graduation dates, no GPA — age-bias mitigation. Per resume-master.md.}
```

**Step 3b.5a — Bullet rendering principles (apply during selection AND ordering):**

These principles supplement the bullet bank. Drafts that violate them are deviating from the master and should be reverted before render.

1. **Outcome-first ordering within a chapter.** When 2+ bullets cover the same chapter, order them so launch / metric / result bullets precede scope / context bullets. The scope bullet ("operated as sole PM in ...") is supporting context; the outcome bullet ("launched {Product} with 3K MAU") is the lede. Don't lead with team structure. Pattern: lede outcome → next outcome → scope/autonomy framing → secondary outcomes → enabling work (prototypes, alignment, etc.).
2. **De-jargonize for outside readers.** Never use an internal system name as the *subject* of a bullet — the reader doesn't know what it is. Rewrite the same fact in language a generic enterprise PM would recognize: "aligned 4 enterprise-product teams with conflicting data models," "resolved a cross-team blocker on a critical Finance dependency." Internal team names can appear *only* as parenthetical detail; a well-known third-party vendor name can stay since the reader recognizes it, but never as the headline noun.
3. **Operating-level evidence is high-signal for senior roles.** When the JD targets a senior IC who can run without scaffolding (sole-PM / 0-to-1 / "ships independently"), include the autonomous-operating bullet (tag `autonomous-operating`) — e.g. sole PM of a suite under a multi-VP steering committee. **State scope, never a level or a promotion** (no "Senior / promoted from ..."); see the authoring rules.
4. **Action + Metric + Impact (the "so what").** Every lede bullet should close on the business or user impact, not stop at the raw metric. "Drove MAU 60% to 70%" is a metric; "...60% to 70%, making it the default self-serve surface and deprecating the prior vendor tool" answers "so what." Light edits to append an impact clause are allowed; never fabricate a result the bullet bank doesn't support. Keep the action verb (and, where natural, a JD skill-word) toward the front of the bullet.
5. **Bullets are outcomes, NOT behavioral-STAR / process narratives.** A bullet states what changed + domain context; the *how/why* (the pilot, the pushback, root-cause "diagnosed X not Y against leadership's gut") is interview material. Cut editorializing ("not UX," "against leadership's gut," "without scaffolding") — it reads like a behavioral answer and weakens the line. Every bullet must answer "why should anyone care"; if it can't, sharpen the outcome or cut it.
6. **Impact-first / the layman test.** The FIRST clause must tell a non-expert recruiter *what the thing does / who it helps / what changed* — BEFORE any mechanism. Mechanism (multi-agent, orchestrator, eval rubric, tool-grounding) is optional supporting detail *after* the impact, or cut. A bullet a layman can't parse the purpose of FAILS. Example: NOT "Spearheaded {Product}, a multi-agent system where an orchestrator routes…"; INSTEAD "Built my org's first AI product, {Product} — it lets finance partners get trusted answers from their data in plain English, helping cut Finance-Manager hours; architected it as a tool-grounded multi-agent system so it never invents a number."
7. **Gloss every named internal product on first mention.** A product name means nothing outside the company — attach one plain-language phrase of what it is/does ("{Tracker} — lets budget owners see and manage their team's spend in real time").
8. **No vague intensity words.** Ban "hardest / biggest / toughest / most challenging / most difficult." Replace with a specific, substantiated descriptor or a quantifier ("the most stakeholder-complex tracker, spanning three orgs"), never an unsupported superlative.
9. **No "absence" phrasing.** Don't define scope by what was missing ("without a manager," "without scaffolding"). State autonomy positively ("as the sole PM," "owned sign-off across all four teams," "drove four teams to a single signed-off solution").

**Per-bullet checklist (apply to EVERY experience bullet before render):** [1] impact-first/layman-readable? [2] named internal product glossed? [3] no vague intensity word? [4] no internal jargon as the subject? [5] ends on an outcome/"so what"? [6] no level/promotion, no editorializing, no "absence" phrasing? Any "no" → fix or cut.

**Per-section checklist (apply to EVERY section):** Summary (<=3 sentences, products carry impact, no roots/tenure/team/re-org/generic-close); Areas of Expertise (~5 concrete-method rows, leads with stakeholder leadership, no skill-dump/commodity/internal-name); each Experience sub-section (every bullet passes the per-bullet checklist); Earlier Experience (one-liners, contiguous timeline incl. any acquisition); Skills (only differentiating/JD-required). The Judge (3b.8) re-checks both sweeps.

**Step 3b.6 — Render to DOCX + PDF** via the render pipeline:

```bash
${JOBSEARCH_DIR}/_tools/render-resume.sh ${JOBSEARCH_DIR}/resume/<company-slug>-<role-slug>.md
```

The script outputs `<company-slug>-<role-slug>.docx` and `<company-slug>-<role-slug>.pdf` next to the markdown source.

**Step 3b.7 — ATS keyword-coverage gate + length check.** The render script automatically prints the first 30 lines of the DOCX text extraction. Verify:
- Name, contact info, and section headers all appear correctly.
- No mojibake (e.g., `'??` for arrows). If present, re-check resume-master.md and per-role markdown for non-ASCII characters.
- **Keyword-coverage gate.** From the JD (read in 3b.1), build a checklist of its required skills/tools + recurring role nouns (e.g. `roadmap`, `stakeholder management`, `experimentation` / `A/B testing`, plus any named tools like `Looker`, `SQL`, `Amplitude`). Confirm each *truthful* keyword appears in a bullet or the Skills section. **Report the coverage count** in the per-role report (e.g. "JD keyword coverage: 9/11"). Add missing truthful keywords to the Skills section (or work them into a bullet) and re-render. Never fabricate a tool/skill you haven't used.
- **Length check (HARD, measured) — the 2-page limit is a PRIORITIZATION forcing function, not a formatting one.** Senior+ resume = **1 tight page preferred, 2 pages MAXIMUM**. After rendering, read the **`PAGES:`** count the render script prints (a direct /Type/Page count of the PDF). **3+ pages = not done.** **The render stylesheet is a FIXED, readable density — fit the page by CUTTING the lowest-value content, NEVER by shrinking type, line-height, or margins.** When over length, cut in this order: **(1) generic "good citizen" bullets** (new-PM mentorship / ramp-up, "introduced QA," events hosted, "maintained team health" — low signal for a hiring bar); **(2) the least-JD-relevant bullets**; **(3) the oldest-chapter / weakest-impact bullets**; then shorten any remaining verbose multi-line bullets. **Protect** bullets that carry a named product + a metric + a JD must-have. Budget guide: ~14-16 total experience bullets; expand the 2 most recent teams, compress the rest. Don't dump every relevant bullet to "cover" a JD — pick the strongest few and cut the rest.

If any required keyword is missing or the length is off, edit the per-role markdown and re-render. Emit this as a **JD-match scorecard** the Judge (3b.8) consumes: `coverage X/Y + MISSING: {...}`.

**Step 3b.8 — Judge pass (generate → evaluate → revise).** This is the standout gate; do NOT skip it. Run the rendered resume through the rubric at `.claude/skill-modules/resume-judge.md`: score the 6 criteria (impact/layman-clarity, JD-match, relevance, **differentiation**, honesty, scan/format) PASS/FAIL **plus the per-bullet sweep and per-section checklist**, **rewrite only the FAILs**, re-render, and re-judge once (cap 2 iterations; log residual FAILs honestly, never fake a pass). Pull only from `resume-master.md` / work-history — never fabricate; surface `[NEED: …]` gaps to the user instead. Report the scorecard in the per-role output. (Pattern borrowed from OSS generate→judge tailoring loops + JD-match scoring; it's what separates a tailored resume from a generic one.)

**Persist the scorecard (REQUIRED — for auditability):** the per-role report (3i) is ephemeral, so also **write the final scorecard to `${JOBSEARCH_DIR}/resume/<company-slug>-<role-slug>-judge.md`** — the full 6-criterion table + the per-bullet sweep + per-section checklist + residual `[NEED]`s + which iteration passed. This is the durable record a reviewer (or `qa`) can re-read; without it, "the Judge ran" is unverifiable after the session.

### 3c. Write the cover letter (skip if `--no-cover`)

**Cover letters are PDF-only. Author in `.md` (transient), render to PDF, then delete the `.md`.** Final deliverable = `<slug>.pdf`; never leave a cover `.md` behind.

Write to (transient): `${JOBSEARCH_DIR}/cover-letters/<company-slug>-<role-slug>.md`

```markdown
# Cover Letter — {Company} ({Role})

<!-- Draft generated {YYYY-MM-DD}. Opener: {ambiguity / AI-technical / finance-enterprise}. (HTML comment, never renders — authoring rule on metadata.) -->

{Opener from synthesis/positioning.md, with [Company] and [X] filled from JD/priorities.}

{Middle: 1–2 specific accomplishments from chapter chosen in 3a, quantified, tied to what the role needs.}

{One more accomplishment OR a first-person work-principle + concrete example. NO peer quotes anywhere in the cover body (authoring rule on peer quotes) — convert any peer-attributed trait to a first-person principle.}

{Close: one-sentence ask for conversation.}

— {Your Name}
```

**Then render to PDF — and only delete the `.md` if the PDF actually rendered:**
```bash
${JOBSEARCH_DIR}/_tools/render-cover.sh ${JOBSEARCH_DIR}/cover-letters/<slug>.md \
  && rm -f ${JOBSEARCH_DIR}/cover-letters/<slug>.md
```
`render-cover.sh` prepends a letterhead (name + email + LinkedIn — **NO phone**), strips the `# Cover Letter` H1 + HTML-comment metadata, and writes `<slug>.pdf`.

**Render-failure handling (do NOT over-report):** `render-cover.sh` exits non-zero if **pandoc or a PDF engine is missing** (covers are PDF-only). The `&&` means a failed render leaves the `.md` in place — correct. **If the PDF did not render, do NOT report the cover as staged/done.** Confirm the `.pdf` exists (`test -f <slug>.pdf`) before counting it; if it's absent, report the cover line in 3i as `cover: NOT rendered — install pandoc + a PDF engine, then re-run render-cover.sh (.md kept at …)` and reflect that in the tracker/queue note. Report the cover artifact as the **`.pdf`** in 3i only when it exists.

### 3d. Build the contacts list

Path: `${JOBSEARCH_DIR}/networking/contacts-<company-slug>-<role-slug>.md`

**Three-step sourcing:**

#### 3d.0 — Parse the JD for team-name candidates (topical-relevance vector)

The JD often names the destination team for this role (e.g., "join the Enterprise Platform Technology team", "the Data Platform group", "the AI Solutions org"). People on the named team are **more valuable than high-mutual-count 2nd-degree contacts** — their professional context maps directly to the JD. This vector also bypasses the company-slug-lookup problem (e.g., a fintech vs. a healthcare company that share a name).

1. **Parse the JD** (already read in Step 3b.1) for team-name candidates using LOOSE matching:
   - Match capitalized noun phrases (1–4 words) within ~5 words of the keywords: `team`, `group`, `org`, `organization`, `function`, `division`.
   - Examples that match: *"the **Enterprise Platform Technology** team"*, *"join the **AI Solutions** group"*, *"the **Data Platform** org"*.
   - **Trim noise:** drop bare generic words (`Recruiting`, `Engineering`, `Product`, `Hiring`, `Leadership`, `Operations` standalone) that could appear in any JD.
   - **Cap: top 3 candidates** per role.
2. **For each candidate, run a LinkedIn people search via Chrome MCP:**
   - URL: `https://www.linkedin.com/search/results/people/?keywords=<URL-encoded "TeamName Company">&network=%5B%22F%22%2C%22S%22%5D` (filters 1st + 2nd degree).
   - `wait_for "Search results"` + `take_snapshot`. Extract first ~10 results: name, current title, connection degree (often shown as a small "1st" / "2nd" / "3rd" badge — capture if visible; mark TBD otherwise), mutual count.
   - **Cheap currency pass (free — no nav):** each search row carries a `Current: … / Past: …` line that LinkedIn derives from the Experience section. **Drop anyone whose row shows {Company} under `Past`** — they've left (the headline may still say otherwise). This catches most departures with zero navigation.
   - For top 1–2 candidates per search where degree is TBD, click into the profile to confirm — but only within the anti-bot budget.
3. **Tag findings** with `[on-team: <TeamName>]` appended to the contact's name in the contacts file. This tag **promotes the contact within their tier** — a 2nd-degree with `[on-team]` outranks a 2nd-degree without.

#### 3d.1 — Mutuals-via-warm-intros + company /people/ page

1. **Read warm-intros.md** for any mapped mutuals at this Company.
2. **Chrome refresh (skip if `--no-chrome`)** — if `warm-intros.md` has fewer than 3 mapped contacts for this Company, OR was last updated >14 days ago, refresh now:
   - `mcp__chrome-devtools__navigate_page` to `https://www.linkedin.com/company/<slug>/people/`.
   - `wait_for` + `take_snapshot`. Extract visible mutuals: name, current role, mutual-count, 1st/2nd degree.
   - Also scan the JD page itself if accessible — the "Meet the hiring team" block names the hiring manager(s) directly.
   - Append findings to `warm-intros.md` for the Company (so the next role at the same Company benefits).

#### 3d.2 — Anti-bot budget reconciliation

**Cap: ≤5 navigations per role for contact discovery, total across 3d.0 + 3d.1.** Typical allocation:
- 3d.0: 1–3 navs for team-name searches + 1–2 reserved for profile click-throughs to confirm degree
- 3d.1: 1 nav for the /people/ refresh

If the JD yields 0 team-name candidates, 3d.0 contributes 0 navs and the full budget goes to 3d.1. If 3d.1 has nothing left (e.g., a company-slug-lookup failure), the full budget goes to 3d.0. Pacing: ≥2s between same-domain navs.

#### 3d.2a — Currency validation (MANDATORY before a contact is kept)

The directory and even LinkedIn headlines/snippets go stale — the most attractive contacts (VPs, well-known PMs) are the *most* likely to have quietly moved on. **Never keep a contact on the strength of a headline alone.** Two passes:

1. **Cheap pass (done in 3d.0/3d.1):** drop rows whose search `Current:/Past:` line shows the company under `Past`.
2. **Deep confirm (for the FINAL ≤5 you'll actually message):** open each kept contact's LinkedIn profile and read the **Experience section** — confirm **{Company} is the top/current entry with an open "Present" end-date** (and note the start date to gauge recency + seniority). **Drop anyone whose current Experience entry is a different employer.** Budget: these profile-opens take priority over breadth; allow up to **5 validation navs** for the shortlist *on top of* the 5 discovery navs in 3d.2, pacing ≥2s.

#### 3d.3 — Get a personal email (PREFERRED channel — email beats LinkedIn DM)

**Why this step exists:** LinkedIn DMs and connection-request notes get low reply rates. **A personal email is the highest-response channel you have**, so for the shortlisted *current* contacts you actively go get one — and prefer it over any LinkedIn route.

For each kept contact (currency-validated in 3d.2a):

1. **Alumni directory (primary — any contact who could be an alum of a school you attended):** use your school's alumni directory.
   - Filter the **Company / organization** facet = {Company} (note the exact label + count; some companies appear under two labels — select both), **or** search the contact by name.
   - The directory is **badly stale** → only keep a hit you've currency-validated via Experience (3d.2a).
   - On the profile, open the email panel → capture the **personal email** (the personal-inbox address, not the alias). Note the **career-support flag** if shown (alumni who opted in to help → highest reply odds).
   - Tag in the contacts file: `[email: <personal-addr> — alumni directory]`.
2. **Non-alumni — aggressive work-email harvest (apply to EVERY non-alumni kept contact, incl. strong 1st-degree non-alumni people):** most target contacts aren't alumni, so this is where the bulk of emails come from. Work the ladder, cheapest/most-reliable first, and stop at the first **verified** hit:
   1. **Directly visible personal email** — check the person's own surfaces: LinkedIn Contact-info panel, personal site / portfolio, GitHub profile, X/Twitter bio, Substack/blog "about", conference speaker pages, podcast show-notes. A self-published address is the best non-alumni email (personal inbox, no guessing).
   2. **Find the company email pattern** — Hunter.io domain search (free tier shows the dominant format, e.g. `flast@`, `first.last@`, `first@`), or Apollo / RocketReach. Note the pattern + the domain (watch sub-brands).
   3. **Generate candidates** from the pattern (`first.last@`, `flast@`, `first@`, `f.last@`) and **verify deliverability** — Hunter Email Verifier, Apollo, or NeverBounce. Easiest in-flow: the **Apollo or Clearbit Connect Gmail extension** in your logged-in browser confirms an address right in the compose window.
   4. **Tag by confidence:**
      - `[email: <addr> — verified]` (Hunter/Apollo says *valid*, or it was directly visible) → usable for sending.
      - `[email: <addr> — pattern, UNVERIFIED]` (matches the company pattern but verification was inconclusive / catch-all domain) → **do NOT cold-send to this** (bounce/spam risk to your personal email); keep only as a note, and prefer a LinkedIn channel instead.
   - **Never fabricate** an address, and **never present an unverified guess as verified.**
3. **No verified email found:** fall back to the LinkedIn channels in 3e (DM / connection-note / InMail / broker). An unverified pattern-guess does **not** count as an email for the `📧` promotion.

**Reputation guardrail:** only your **personal email** sends, and only to **verified** or directly-visible addresses. A catch-all/unverified guess is never cold-emailed — protecting deliverability matters more than one extra contact.

Run 3d.3 for every relevant company — getting an email is the goal, not a last resort. (The alumni directory is also a discovery vector in its own right when LinkedIn warm coverage is thin: filter by company → currency-validate → it can surface a current alum you'd otherwise miss.)

**Score each candidate contact** by connection strength. **Tier 0 outranks Tier 1** — an active DM thread is the warmest possible bridge.

**📧 Personal-email promotion:** a contact for whom 3d.3 captured a **personal email** is promoted to the **top of the recommended list within its tier** (and flagged `📧`), because email is the channel that actually gets replies. A career-support-flagged alum with a personal email is the single strongest cold contact type.

**ALSO tag each candidate with `1st-degree` or `2nd-degree`** — this drives the channel choice in Step 3e.

- **Tier 0 — Active DM history with you.** Cross-reference the candidate against the Step-2.5 DM-history index. If a person at this Company already has an active DM thread with you → Tier 0. Highest priority for direct outreach AND highest priority as a mutual-broker if mentioned in a message to a stranger at the company.
- **Tier 1 — Direct ex-coworker:** worked at a current/prior company with you (per `career-timeline.md`). Strongest non-DM tie. Usually 1st-degree; if not, treat as a 2nd-degree candidate with the broker route preferred.
- **Tier 2 — Same company history different team:** same former employer but different team; same school; same earlier employer.
- **Tier 3 — 1st-degree LinkedIn mutual, no obvious shared history:** worth a try if they're in a PM-adjacent role or named on the JD as hiring team.
- **Tier 4 — 2nd-degree:** **NOT demoted.** With **LinkedIn Premium Career**, a connection request **+ a ≤300-char note** reaches any 2nd-degree contact directly. Keep 2nd-degree contacts in the recommended list; channel = `Connection request + note` (hard-cap **290 chars**, count and report it). A broker mutual or `[on-team]` match (below) still *promotes* a 2nd-degree contact, but is no longer *required* to keep them.
  - **3rd+ degree** still can't take a plain connect — keep one only if a Premium path applies, in this order: (1) **Open Profile DM** — if the target shows a Premium badge / a `Message` button on the card or profile, DM directly (full length, no cap); channel = "LinkedIn DM via Open Profile". (2) **InMail** — Premium budget is **~5/month**; reserve for high-value targets with no warmer route. (3) **Broker mutual:** a Tier 0–3 contact at the same Company intros you — surface as `ask <broker> for an intro to <target>`. (4) **Visible work email** (company site / Apollo / RocketReach — only if genuinely visible; don't fabricate).
  - **Promotes any tier — hiring-team-on-JD:** the target is named in the JD's "Meet the hiring team" block; the portal usually exposes a contact path; note it.
  - **Promotes any tier — JD-team match (`[on-team]`):** the target's current role maps to a team named in the JD (Step 3d.0). Not the hiring manager, but on the destination team — topical relevance bumps them up.

If a **3rd+** candidate has none of the Premium paths above, **drop them** with a coverage note: *"<Name> is 3rd+ degree, no Open-Profile / InMail-worthy / broker / email route."* (2nd-degree contacts are not dropped on reachability — Premium connect+note covers them.)

Pick **up to 5 contacts**, prioritizing tier 0 → 4. Output:

```markdown
# Contacts — {Company} ({Role})

> Generated {YYYY-MM-DD}. Source: warm-intros.md for {Company}{; refreshed via Chrome if applicable}. DM-history index from Step 2.5. Each contact carries an **Email** field (from 3d.3) and a `📧` flag when a personal/verified email was captured; **within each tier, `📧` contacts sort first** (email = preferred channel). Every kept contact is currency-validated via the Experience section (3d.2a).

## Tier 0 — Active DM threads ({N})
### {Name} {📧 if email captured}
- **Current role:** {role at Company} — *Experience-confirmed current ✓*
- **Email:** {personal addr — alumni directory | verified work addr | — none found}
- **DM context:** {1 line on the last DM thread — when, topic — pulled from Step 2.5 index}
- **Suggested ask:** {Direct, low-friction — e.g., "Hey, came across the X role at your company — would you be open to a 5-min reaction?"}

## Tier 1 — Direct ex-coworkers ({N})
### {Name}
- **Current role:** {role at Company}
- **Connection:** {Worked together at {prior company} on {team/project} {dates}}
- **Suggested ask:** {Quick advice call about the role / 5-min intro to the hiring manager}

## Tier 2 — Shared history ({N})
### {Name}
- ...

## Tier 3 — 1st-degree mutuals ({N})
### {Name}
- ...

## Tier 4 — 2nd-degree / named hiring-team ({N})
### {Name}
- ...

## Coverage note
{If <3 contacts found across all tiers, flag: "Sparse coverage for {Company}. Consider an interactive LinkedIn pass: search '{role keyword} at {Company}' and add 2nd-degree mutuals to warm-intros.md before sending outreach."}
```

### 3e. Draft personalized outreach messages

Path: `${JOBSEARCH_DIR}/networking/outreach-<company-slug>-<role-slug>.md`

One message per contact in the contacts list (max 5).

**Channel preference — highest response first:**
1. **Personal email** (from 3d.3 — alumni directory or verified) — **always prefer this when you have it**, even for a 1st-degree contact. It's the channel that gets replies.
2. **Verified work email** (3d.3 secondary).
3. **LinkedIn DM** (contact already 1st-degree).
4. **Connection request + note** (2nd-degree, ≤290 chars).
5. **InMail** (~5/mo budget) / **broker intro** — last resort.

**Personal-email format (channel 1–2):** ≤120 words. For an alum, open with the **shared-alum** tie (claim only the affiliation that's actually true); name one specific, true reason you're emailing *them* (their team/product); give a low-friction ask ("15 minutes to hear how you think about X"); **never ask for a referral in email #1.** Send from your personal email; **one** follow-up after 4–5 days. **Honor the resume-authoring rules:** no level/seniority claim, lead impact with adoption/hours-saved (never a single deprecated spend figure), gloss internal product names, pass the layman test, "my org's first AI product" framing.

**For the LinkedIn channels (3–5), format depends on whether the contact is already 1st-degree:**

**For 1st-degree contacts (Tier 0/1/2/3 already connected):** write a full DM. No character cap. 3–5 sentences, casual, no formal salutation. Opens with a specific shared point, states the role + 1-line "why this resonates," asks for one specific small thing, closes warmly.

**For 2nd-degree contacts that survived the Step-3d demotion:** write **two variants** —
1. **`Note` (≤300 chars, plain text, no markdown):** the message attached to the connection request. Format: brief greeting + 1-line shared connection or context + 1-line role + ask. **Hard-count the characters** (`python3 -c "print(len('...'))"`) and report the count in the heading (e.g., `### Note (chars: 286)`). Cap at 290 chars for safety margin.
2. **`Follow-up DM` (full length):** to send after the connection request is accepted. Don't repeat the shared-connection callback.

**For broker-mutual recommendations (a Tier 0/1/2/3 contact who should intro to a 2nd-degree target):** the outreach is **to the broker, not the target**. The ask is "would you be willing to introduce me to <target>?" — full DM since brokers are by definition 1st-degree.

**Lead with team-match for `[on-team]` contacts:** when a 2nd-degree contact has the `[on-team: <TeamName>]` tag (surfaced via Step 3d.0), the connection-request note should **lead with the JD-team match** ("found you on the {TeamName} team named in the JD I'm applying to") rather than mutual count. The team match is more specific and signals deeper research than "we share N mutuals." Use this opener even if the mutual count is high.

**DM-history priority when picking a mutual to name in the message body:** When a message to a stranger (Tier 3/4 without `[on-team]`) needs to reference a shared connection ("X mentioned you," "we both know Y"), **prefer mutuals that appear in the Step-2.5 DM-history index** — a DM-history mutual is someone the broker can actually vouch for and reach quickly.

**Tier-0 message tone:** drop the formal positioning pitch. Open with a callback to the prior DM context ("hope the {prior topic} is going well"), state the role briefly, ask for a 5-min reaction or an intro. Don't re-pitch yourself — they already know who you are.

```markdown
# Outreach — {Company} ({Role})

> Generated {YYYY-MM-DD}. {N} messages drafted. Status field updates manually.

## {Contact Name} — Tier {N} ({1st-degree | 2nd-degree})

**Channel:** {LinkedIn DM (already connected) | Connection request + note (not connected) | Email at <addr> (visible on Apollo) | Ask <broker name> for an intro}
**Status:** unsent
**Connection:** {1 line context from contacts file}

{For 1st-degree:}
### DM

> Hi {first name},
>
> {Specific shared point.}
>
> {1-2 sentence pitch — Company + role + why-it-resonates.}
>
> {Specific ask.}
>
> Thanks either way.
> — {Your Name}

{For 2nd-degree:}
### Note (with connection request, chars: {N})

> {≤300-char note}

### Follow-up DM (after they accept)

> {Full message — don't repeat the shared-connection callback from the note.}

---

## {Next contact} — Tier {N}
...
```

### 3f. Story-reuse check

After writing the cover letter, check: which `stories/NN-*.md` would back this role in interviews? If you'd reuse the same 2 stories as the previous role drafted this session, flag to the user:
> *"⚠️ Reusing {story-title} for the Nth role in a row. stories/ has {N} entries — log 'need a 3rd deployable story for AI-PM roles' in work-history/career-timeline.md."*

### 3g. Mark the queue row `✎ DRAFTED` (REQUIRED — same turn)

**The role STAYS in `queue.md` — do NOT create a tracker row, do NOT remove it from the queue.** Per the tracking model (`docs/PRD.md` §4), a drafted-but-not-applied role lives in the queue marked `✎ DRAFTED`; the `applications/tracker.md` row is created **later** by `/job-search-track applied` when you actually apply. There is no `drafting` tracker status — that kept the funnel polluted with roles never pursued.

Edit the role's `queue.md` **Why** cell to append:

`✎ DRAFTED {today} — resume{+cover} staged (resume/<slug>.*); judge {scorecard}; {N} contacts. Apply → /job-search-track applied "{Company} / {Role}".`

This is the invariant: **every materials bundle is accounted for by a `✎ DRAFTED` queue annotation written the same turn.** If you can't annotate the queue row, don't write the bundle.

### 3h. (the role stays in the queue)

No queue deletion at draft time. The row leaves `queue.md` only when `/job-search-track applied` moves it into the tracker. Preserve the rest of the queue table verbatim.

### 3i. Per-role report-back

```
✓ {Company} — {Role}
  resume:    job-search/resume/{slug}.md
  cover:     job-search/cover-letters/{slug}.md
  contacts:  job-search/networking/contacts-{slug}.md ({N} contacts: T1={N1}, T2={N2}, T3={N3})
  outreach:  job-search/networking/outreach-{slug}.md ({N} messages)
  judge:     {JD-match X/Y} | 6-criteria {n PASS / n FAIL} | rewrites: {what changed} | residual: {[NEED]s or "none"} | saved: resume/{slug}-judge.md   ← REQUIRED (invariant 4); if this line is missing, the role isn't done
  queue:     row marked `✎ DRAFTED` (stays in queue; apply → /job-search-track)
  {story-reuse warning if any}
  {sparse-coverage note if from 3d}

Continue to next? (y/n)
```

Wait for `y`. `n` stops the session cleanly.

## Step 4 — End-of-session summary

```
Drafted N applications this session.

Files written:
  resume/             +N
  cover-letters/      +N
  networking/contacts-*  +N
  networking/outreach-*  +N
Queue:                N rows marked `✎ DRAFTED` (still in queue)
Judge:                N/N resumes passed the 6-criterion gate {list any residual [NEED]s per role}

Next steps:
- Review each draft + outreach message
- Send outreach first (lower friction; replies set up warmer applications)
- After you apply, run `/job-search-track applied "Company / Role"` — that creates the tracker row and clears the queue row

{If any story-reuse warning fired:}
Behavioral-stories bottleneck — N drafts reused the same stories. Add new STAR stories this week.

{If any sparse-coverage note:}
Consider interactive LinkedIn pass to add 2nd-degree mutuals for: {company list}
```

## Edge cases

- **Queue row missing URL:** draft using only Company + Role; note in resume that JD wasn't read; cover letter uses generic opener.
- **Company already has a draft:** append `-v2.md` suffix; note the reason at top of new file.
- **Queue annotation fails (can't mark `✎ DRAFTED`):** delete the resume + cover + contacts + outreach you just wrote. Invariant 1 must hold (no bundle without its queue annotation).
- **No mutuals at all for a company in warm-intros.md and Chrome refresh also returns nothing:** contacts file lists zero contacts. Outreach file is created empty with a header note: "No mutuals mapped — skipping warm outreach; apply cold via the portal." Don't fail the role.
- **`--no-chrome` passed, but warm-intros.md is sparse for the Company:** flag sparse coverage in the contacts file and proceed with whatever's there. Don't fail the role.
- **DM-history index returns 0 entries (LinkedIn messaging page empty / load failed):** continue without the Tier 0 bucket; flag at end-of-session report so the user knows the DM-priority feature didn't get to fire.
- **Top-5 contains a role where the JD was never fetched:** score using Company + Role + Location + priorities.md alone; flag in the per-role report that the rank is title-only.

