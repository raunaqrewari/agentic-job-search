# Mock-interview rubrics — pass/fail calibration

> **TEMPLATE.** This is the **candidate-agnostic** scoring library — it ships ready to use and contains no personal data. Keep the round-type rubrics (A–E), the universal scale + verdict, and the output format verbatim. The only `<placeholder>` is `[focus_company]` (the company the round is run against) and the EXAMPLE score-target ladder, which you tune to your own prep timeline.

**What this is:** the **candidate-agnostic** scoring library for the blind mock-interview panel. Round-type rubrics that turn an interview transcript into a **Hire / No-Hire / Additional-Round** verdict with per-phase reads.

**Who reads it:**
- the **blind interviewer agents** — for their "calibrate out loud" closing read and to emit the verdict at end-of-session. (Reading this is **allowed** for blind interviewers: it contains *no* information about this candidate — same status as the bank's "Looking for / red flags".)
- the **coach / `interview-capture`** — to score a session and log it to [`practice-log.md`](practice-log.md) bucket (B).

**Provenance.** Structure adapted from phase-weighted senior-PM grading rubrics, a published Analytical-Thinking interview guide, and a "how you're actually graded" eval ladder. **Generalized** away from any one company: the hire bar is **Senior+ at `[focus_company]`**, the company in the prompt. Treat the percentile anchors as directional, the phase weights and markers as the real signal.

---

## The universal scale + verdict

Score each dimension **independently** (excellence in one can't mask weakness in another), 1–5, percentile-anchored to the Senior+ bar at `[focus_company]`:

| Score | Band | What it means |
|---|---|---|
| **5** | Exceptional (top ~5%) | Immediate hire. Senior+ strategic thinking throughout; natural, confident; differentiated. |
| **4** | Strong (top ~20%) | Likely offer with strong signal. Solid execution + good depth; minor gaps. Meets the bar consistently. |
| **3** | Adequate (at the bar) | Mixed — some strong, some thin. Structure present but may lack depth. **Would need another round to decide.** |
| **2** | Weak (below bar) | Significant gaps across areas; would not advance. |
| **1** | Poor | Major deficiencies; interviewer would end early. |

**Overall = weighted mean of the phase scores** (weights per round type below), reported as `X.X/5`.

**Verdict mapping (the true pass/fail):**
- **≥ 4.0 → Hire** (strong-signal pass)
- **3.0–3.9 → Additional-Round-Needed** (on the bar, not a clear yes)
- **< 3.0 → No-Hire**

A single dimension at **1** caps the verdict at **Additional-Round-Needed** regardless of the mean (one disqualifying gap is enough to re-test).

### The hire-confidence ladder (qualitative gloss)

The score says *how strong*; this says *what shape of strong*. Use it in the executive summary.

- **Approaching hire** — structure is there but typical/shallow; e.g. segmentation not MECE, problems real but prioritization questionable. (≈ 3.)
- **Hire, moderate** — evaluates multiple options, picks a meaningful one and explains *why*; solution is clear and somewhat transformative. (≈ 4.)
- **Hire, high confidence** — **calls out risks unprompted**, understands **technology fit** for the problem, reads as a **creative innovator**. This is the marker that separates 4 from 5 — it is rarely about *more structure*, it's the explicit reasoning behind each choice plus risks raised before being asked. (≈ 5.)

---

## Cross-cutting tells (apply on every round)

These ride alongside the phase scores — fold them into the relevant dimension and the executive summary:
- **Number discipline** — estimates with a *stated method* and confidence, never "high/medium/low."
- **Company specificity** — unmistakably `[focus_company]`'s answer, anchored in its real products/strategy/metrics; ≥3 specific references woven through (not name-dropped).
- **Reads as senior, not formulaic** — natural confidence, varied structure, lives the framework rather than reciting it.

---

## Round-type rubric A — Product sense

Phases + weights (the answer arc; see the 4-phase spine in [`mock-interview-bank-axis1-product-sense.md`](mock-interview-bank-axis1-product-sense.md)):

| Phase | Weight | 5 (exceptional) markers | Red flags (≤2) |
|---|---|---|---|
| **1. Setup & assumptions** | 15% | 3–4 specific, contextual assumptions showing real `[focus_company]` knowledge; confident game plan; check-in shows collaborative leadership | generic assumptions ("I'll focus on US/mobile"); robotic or missing game plan; no check-in |
| **2. Product motivation** | 20% | connects product to a deep human need; sophisticated strategic/competitive context; specific, guiding mission; **no solution-jumping** | feature-focused, no "why"; generic mission; jumps to solutions |
| **3. Segmentation** | 20% | 4–5 ecosystem players + a strategically-defended focus; **3 MECE segments by motivation/behavior, not demographics**; vivid, specific persona | demographic or overlapping segments; generic persona; no ecosystem view |
| **4. Problem identification** | 20% | detailed 6–8 step user journey with emotional states; 3 problems via **frequency × severity**; problems are *obstacles* not *needs*; ties to mission | shallow journey; conflates needs with obstacles; weak prioritization |
| **5. Solution development** | 20% | 3 *meaningfully different* solutions (not variations); impact-vs-effort with explicit reasoning; V1 = features + flow + integration + metrics; GTM leverages `[focus_company]` assets; **names risks unprompted** | solutions are variations; vague V1; no risk awareness |
| **6. Wrap-up** | 5% | concise summary tied back to mission + 2–3 success metrics with targets | no wrap-up; no metrics |

**Cross-cutting dims (score, don't weight into the mean — report alongside):** Natural communication (1–5), Company-specific depth (1–5, ≥3 references), Pacing (On-target / Too-brief / Too-long against a ~35-min round).

---

## Round-type rubric B — Analytics / Analytical Thinking

Parts + weights (the AT spine; see [`mock-interview-bank-axis1-analytics.md`](mock-interview-bank-axis1-analytics.md)). Spine: *Problem space → Mission → Goals → Sub-goals → Metrics (incl. NSM) → Tradeoff.*

| Part | Weight | 5 (exceptional) markers | Red flags (≤2) |
|---|---|---|---|
| **1. Product rationale** | 20% | thinks deeply about problem space (B2B/B2C, stage, competitors); names stakeholders without over-doing it; goes beyond obvious JTBD to *value to the company*; cuts scope deliberately | stakeholder laundry-list; surface JTBD only; no scope cut |
| **2. Goal setting** | 20% | plain-English goals specific to *this* product (not generic AARM); broken into actionable sub-goals; **litmus test — one org pillar could own/move the goal** | recites acquisition/retention/engagement; goals too broad for any team to move |
| **3. Measuring metrics** | 35% | behavior→metric translation via a short user-journey; **precise definitions** ("what counts as active?"); avg-vs-median-vs-distribution for skew; retention done right (cohort/J-curve/N-day/unbounded, right *frequency* by product); **NSM covers all stakeholders + isn't lagging**; guardrails/counter-metrics; **every metric is gameable** + names the gaming; ties metrics back to the goals | vanity NSM (DAU); sloppy definitions; metric laundry-list; forgets to tie metrics to goals; no guardrails |
| **4. Tradeoff** | 25% | independently identifies the tradeoff; **distinguishes RCA from tradeoff**; a clear framework (data- / principle- / mission-driven); short- *and* long-term consequences; **decides without all the info** | confuses RCA with tradeoff; "I need more data to decide"; ignores long-term |

**Cross-cutting dims:** number discipline (MDE / baseline / sample sizing), vanity-metric resistance, structure-before-tactics, Pacing (against a ~45-min round; Metrics is the core — most time there).

*For the standalone analytics **cases** (metric-drop diagnosis, A/B design, retention/funnel) score on Part 3 + Part 4 markers plus: hypotheses-stated-before-data with a confirm/refute test each, and the instinct to check instrumentation/seasonality before product causes.*

---

## Round-type rubric C — Behavioral / leadership

5 dimensions, equal weight:

| Dimension | 5 (exceptional) markers | Red flags |
|---|---|---|
| **STAR structure** | tight Situation/Task/Action/Result, ~2 min, action-heavy | meanders; buries the action; no clear arc |
| **Ownership specificity (I-vs-we)** | *my* specific actions named; team credited separately and honestly | all "we"; ownership inferred not demonstrated |
| **Result with metric + method** | a measured outcome + *how* it was measured + (where relevant) the counter-metric | no number, or a number with no method |
| **Stakeholder / conflict depth** | names *who* pushed back + their real underlying interest + the specific move that worked | names the surface position only; no named resistance |
| **Introspection authenticity** | a real mistake + before/after + evidence the change stuck | humblebrag ("I care too much"); vague "I'd start earlier" |

---

## Round-type rubric D — Vibe-coding / live-build

For the live-build PM segment (see the Axis-4 prompt set in [`mock-interview-bank-axis3.md`](mock-interview-bank-axis3.md)). 5 dimensions, equal weight:

| Dimension | 5 (exceptional) markers | Red flags |
|---|---|---|
| **Scoping under time pressure** | ruthlessly cuts to a demoable core; states the cut + why; protects time for the thing that proves the idea | tries to build everything; no scope statement; runs out of time with nothing working |
| **Build-vs-fake judgment** | fakes/stubs what's expensive-and-not-the-point; builds only what proves the product thesis | over-engineers plumbing; or fakes the load-bearing part and demos a hollow shell |
| **Narration of product decisions** | every build choice is a *product* decision said out loud (who it's for, what it proves, what's deferred) | silent coding; narrates syntax not decisions |
| **Code reading / technical feedback** | reads the generated code, spots the load-bearing risk, separates correctness from product behavior, knows the PM/eng boundary | can't read the output; nitpicks style; oversteps into eng's call |
| **Shipped artifact in time (gate)** | a working, demoable thing exists at the buzzer + a crisp "here's what it proves / what I'd build next" | nothing runs; no demo; no next-step thesis |

---

## Round-type rubric E — Hiring-manager / fit round

For the **HM screen / HM round** (and recruiter fit-calls): a broad, role-specific, mutual-fit conversation — *not* a single craft. It's graded on whether you can do *this* job and whether the HM wants you on the team. Composes with Rubric C: when the HM digs into a behavioral story, score that beat on C and roll it into "Judgment & ownership" below. 6 dimensions, equal weight — but see the gating note.

| Dimension | 5 (exceptional) markers | Red flags |
|---|---|---|
| **Role fit & evidence deployment** *(near-gating)* | experience maps to *this* role's core demands; deploys the **role-tailored hook/story unprompted**; leads with the rarest asset for *this* role | talks yourself out of your strongest card (the CV own-goal); leaves the most role-relevant story unplayed; generic experience dump |
| **Motivation — why this / why now** | specific, researched why-role + why-company + why-now; ties to your actual trajectory | generic "excited about the mission"; no real reason this role over others |
| **Narrative & self-presentation** | a 10-sec credential handle → tight themed throughline, calibrated to ~60–90s | rambling "what makes me tick"; buries the lede; no arc |
| **Communication & exec presence** | confident, concise, reads as the level; invites the interviewer in | monologues (the "so much I want to dig into" redirect); hedging / self-deprecation; "a role I can grow into" at a senior bar |
| **Judgment & ownership depth** | one real situation probed for ownership — *Rubric C markers*, contextualized to the role | I-vs-we haze; result with no method; can't name the hard tradeoff |
| **Questions-back & chemistry** | questions reveal product instinct + genuine interest (surfaces an insider metric/tension); warm, low-ego, builds on the HM's points | generic/logistics-only questions; gotcha framing; flat rapport |

**HM-specific scoring notes:**
- The verdict is **more holistic** than a craft round — it's "would I advance them / want them on my team," not a phase-average. Use judgment over arithmetic.
- **Role-fit or motivation at 1 caps the verdict at No-Hire** regardless of the mean — either sinks an HM round on its own (a strong PM who clearly can't do *this* job, or doesn't really want it, doesn't advance).
- **Company specificity is the spine here**, not a cross-cutting nicety — an HM answer that could've been given to any company fails role-fit.
- **Needs role context to score:** Role-fit and evidence-deployment can only be judged against the JD/role's core demands. Score those dimensions only when the round was run with real role context; otherwise mark them n/a and note it.

---

## Output format (what the interviewer / coach emits)

```
OVERALL: X.X/5 — Verdict: [Hire | Additional-Round-Needed | No-Hire]
Confidence band: [Approaching hire | Hire-moderate | Hire-high-confidence]

EXECUTIVE SUMMARY (2–3 sentences): overall read + the single thing that most moved the verdict.

PER-PHASE (each phase/dimension of the round type):
- {Phase}: X/5 — {1-line strength}; {1-line gap}
  · Exemplary quote: "{exact quote from the transcript}"
  · Sharper rewording: "{how to say it to reach the next level}"

CROSS-CUTTING: Number discipline X/5 · Company depth X/5 (refs: …) · Pacing [On-target/Too-brief/Too-long]

TOP 3 STRENGTHS · TOP 3 TO TIGHTEN (each with a concrete how-to)

COACHING FOR NEXT SESSION: 2–3 tactical fixes + 1–2 strategic development areas.
```

When scoring is logged to `practice-log.md` (bucket B), record at minimum: round type, **overall X.X/5 + verdict**, the per-phase scores, and the top thing to tighten.

---

## Score targets (onsite-readiness progression)

Set an `X.X/5` + verdict ladder against your own prep timeline. EXAMPLE:

- **Foundation (early weeks):** ~2.5/5 — reps in, structure forming.
- **Mid (at the bar):** ~3.0/5 — Additional-Round.
- **Inflection:** ~3.5/5 — the turn.
- **Onsite-ready:** **~4.0/5 — Hire bar.**
- **Maintenance (pre-onsite):** hold ≥4.0; drill the lowest phase per loop.

**If flat across ~5 sessions, change the prep *method*, not the volume:** stuck at ~3.0 → solo → peer mocks (solo over-fits your own gaps); stuck at ~3.5 → book coaching targeting your lowest phase; one phase stuck while others clear → drill only that phase for a week.

---

## Changelog

| Date | Change | Source |
|---|---|---|
| `<YYYY-MM-DD>` | Initial rubric library. Universal 1–5 + Hire/No-Hire/Additional-Round verdict + confidence ladder; round-type rubrics A (product-sense 6-phase), B (analytics/AT 4-part), C (behavioral), D (vibe-coding), E (hiring-manager/fit); structured output format; score targets. | phase-weighted senior-PM grading rubric + Analytical-Thinking interview guide + eval-ladder sources, generalized to Senior+ @ [focus_company] |
