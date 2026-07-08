---
description: The resume quality gate. Scores a drafted resume on 6 criteria (impact/layman, JD-match, relevance, differentiation, honesty/provenance, scan/format) PASS/FAIL, rewrites only the FAILs, re-renders, and re-judges once. Called by job-search-draft Step 3b.8 — the un-skippable standout gate; not invoked directly.
---

# Resume Judge — generate → evaluate → revise rubric

> **Reusable evaluator. Called by `job-search-draft.md` Step 3b.8 after a resume is drafted + rendered.** Inspired by OSS tailoring loops (judge scores N criteria, rewrites only the failures, iterates with a no-hallucination policy) + JD-match scoring. Purpose: catch the resume that "blends in" before it's sent.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` before anything. (`paths.jobsearch_dir` → `${JOBSEARCH_DIR}`, `paths.workhistory_dir` → `${WORKHISTORY_DIR}`.) Every path below is written relative to those two variables.

## Inputs
- The per-role resume markdown (`${JOBSEARCH_DIR}/resume/<slug>.md`)
- The JD (already read in Step 3b.1) — for the JD-match scorecard
- The authoring rules — the honesty/level/peer-quote constraints you maintain in `${WORKHISTORY_DIR}/resume-master.md` → "Authoring rules"
- `${WORKHISTORY_DIR}/resume-master.md` — to verify no claim is fabricated

## Procedure (the loop)
1. **Score each of the 6 criteria independently** as PASS / FAIL with a one-line evidence note. Be a harsh Senior+/Staff hiring-manager, not a cheerleader.
1a. **Run the per-bullet sweep:** list EVERY experience bullet and mark PASS/FAIL on six checks — [impact-first/layman-readable] [named product glossed] [no vague intensity word: hardest/biggest/toughest/most-challenging] [no internal jargon as the subject] [ends on an outcome] [level-clean AND no "absence" phrasing: without a manager/scaffolding/involvement]. Any FAIL feeds Criteria 1/6 and must be rewritten.
1b. **Run the per-section checklist:** Summary / Areas of Expertise / each Experience sub-section / Earlier Experience / Skills each get one PASS/FAIL line.
2. **Rewrite ONLY the failed criteria** (don't churn passing sections). Pull only from `resume-master.md` / work-history — **never fabricate** (the judge enforces this; if a fix needs a fact you don't have, flag it as a `[NEED: …]` for the candidate, don't invent).
3. **Re-render** and **re-judge only the previously-failed criteria once.**
4. **Stop** at all-PASS or after **2 iterations** (log any residual FAIL honestly rather than faking a pass).
5. Output the **scorecard** (table below) + the JD-match gap list + what changed.

## The 6 criteria (pass bars)

| # | Criterion | PASS bar |
|---|---|---|
| 1 | **Impact, clarity & the layman test** | Every experience bullet (a) **LEADS with what-it-does / who-it-helps / what-changed, understandable to a non-expert recruiter, BEFORE any mechanism**; (b) **glosses every named internal product on first mention**; (c) ends on an outcome/"so what." **Mechanism-first bullets (e.g., "a multi-agent system where an orchestrator routes…") and unglossed internal product names FAIL.** |
| 2 | **JD-match** | ≥ ~80% of the JD's *must-have* skills/keywords appear (in bullets or skills). Produce a coverage count **X/Y + an explicit MISSING list**; add the truthful missing ones. |
| 3 | **Relevance & focus** | Every line earns its place for *this* JD; no generic filler ("less is more"). **Summary is <=3 sentences with NO tenure-length / team-count / re-org framing ("4 years, 4 teams, multiple re-orgs"), NO generic forward-looking / AI-optimism close, and NO detail already carried by Experience — technical roots/schools appear only if a direct differentiator for this role.** |
| 4 | **Differentiation** | ≥ 2 lines a typical candidate could NOT claim (org-firsts, named shipped products, AI-native craft, builds-with-coding-agents, side projects, distinctive technical roots). **This is the anti-"blend-in" gate** — if it fails, the resume is generic. |
| 5 | **Honesty & level discipline** | **Provenance check (every concrete fact must trace to a source):** every city/location, employer, title, **date range**, and metric in the resume must appear in `resume-master.md`, `seed.md`, `career-timeline.md`, or `source-docs/`. **A fact present in NONE of them is a fabrication → automatic FAIL** (the classic misses: a city the candidate never listed, an invented metric). If a needed fact is absent from all sources, it must be `[NEED: …]`, never invented. **No tenure conflation:** a "N years doing X" claim must match `career-timeline.md` and must NOT merge total career tenure with domain-specific tenure (e.g. "8 years shipping LLM products" when LLM tenure is 2.5 and total PM tenure is 8 → FAIL; say "8 years in product, 2.5 shipping LLM products"). Then: **no past job level/seniority or promotion** in the summary body, experience headers, bullets, or any bio surface — the ONLY allowed seniority word is the targeted title band at the very top; team/role sub-headers stay level-free; no peer quotes; **any single deprecated spend/financial figure the user has retired is flagged as a cut wherever it appears — impact is led by adoption / hours-saved metrics**; "my org's first AI product" not "{BigCo}'s"; internal-end-users not called "consumers." (The user's own authoring-rules file in `resume-master.md` is the source of truth for the exact list.) |
| 6 | **Scan, structure & format** | 6-second scan surfaces seniority-by-scope + domain + a signature win. **Structure:** targeted title band + tagline present under the contact block; an **Areas of Expertise** map (~5 bulleted `capability area - concrete methods` rows) sits near the top and does a DIFFERENT job from the Summary — concrete methods/techniques, NOT theme phrases that restate the Summary or tagline (the redundancy failure mode), NOT a categorized skill dump, NOT commodity skills (`SQL` alone) or internal product names; it should **lead with the user's #1 capability** (e.g. enterprise stakeholder leadership). The **Summary itself is pure narrative** and must not enumerate themes; the **current employer is grouped under team/product chapters** with a neutral header; **Earlier Experience** holds all prior roles + internships; **Education has no GPA/dates**; **timeline is contiguous** — **every date range must trace to `career-timeline.md`; a range that drops a role or implies an employment gap (e.g. "2016–2018" for a role that actually ran to 2020) is an automatic FAIL** — carry any acquired company through to its acquirer. **HARD LIMIT: rendered PDF is <= 2 pages — read the `PAGES:` count the render script prints (a direct /Type/Page count of the PDF); 3+ pages is an automatic FAIL.** Fit the limit by **cutting the lowest-value content** at a **fixed, readable density** — first the generic "good citizen" bullets (mentorship/ramp-up, QA-intro, events, "team health"), then the least-JD-relevant, then oldest/weakest. **A resume crammed to fit (tiny type, no whitespace, run-on bullets) also FAILS** this criterion — readability is part of the bar. 1 page preferred. Bullets are outcomes, not behavioral/STAR narratives; ATS text-extraction parses clean (name, sections, no mojibake, no em-dashes/middots). **Contact line = `City | email | linkedin.com/in/<handle>` ONLY — automatic FAIL if it contains a phone number, a `Phone:` field, OR any unfilled placeholder (`(PHONE)`, `[X]`, `TODO`, `<...>`) anywhere in the resume; and no duplicate contact line.** |

## Output format

```
JD-match scorecard: {X}/{Y} must-haves covered ({pass/fail vs ~80%})
  Missing: {keyword, keyword, ...}

Judge scorecard (iteration {n}):
  1 Impact, clarity & layman   PASS/FAIL — {evidence}
  2 JD-match                   PASS/FAIL — {coverage}
  3 Relevance & focus          PASS/FAIL — {what to cut; summary leanness}
  4 Differentiation            PASS/FAIL — {the standout lines, or "reads generic"}
  5 Honesty                    PASS/FAIL — {any violation; any deprecated spend figure present = FAIL}
  6 Scan & format              PASS/FAIL — {scan result; PAGES: N/2 (measured) — 3+ = FAIL}

Per-bullet sweep:
  {chapter} • "{bullet first words…}"  impact-first:Y/N glossed:Y/N no-vague:Y/N no-jargon:Y/N outcome:Y/N clean:Y/N
  ... (one row per experience bullet)

Per-section checklist:
  Summary:Y/N  Areas of Expertise:Y/N  {each Experience sub-section}:Y/N  Earlier Experience:Y/N  Skills:Y/N

Rewrites applied: {bullet/section → change}
Residual FAILs (if any after 2 iterations): {list, honestly}
[NEED] facts requested from candidate: {list}
```

## Generic / evergreen mode (no JD)

When judging the **un-targeted flagship resume** (e.g. `${JOBSEARCH_DIR}/resume/<your-name>-resume.md`) there is no JD, so:
- **Criterion 2 (JD-match) relaxes** to: "covers the 3 hero arcs' keywords + the top cross-cutting PM/AI/analytics terms a recruiter scans for" — score against that checklist instead of a specific JD scorecard. Report it as `Generic coverage: {what's well-covered} / {any obvious gap}`.
- All other criteria (1, 3, 4, 5, 6) apply unchanged. Differentiation (4) and level discipline (5) matter *more* here, since this resume goes to friends, LinkedIn, and mobile easy-apply unedited.

## Notes
- The judge **never inflates to force a pass** — a logged FAIL the candidate can fix beats a fake PASS.
- Differentiation (criterion 4) is the criterion most correlated with "stands out" — weight it heavily; a resume that passes 1-3,5,6 but fails 4 is competent-but-forgettable.
