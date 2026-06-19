# Mock-interview question bank — Axis 1 (product sense)

> **TEMPLATE.** This bank is **candidate-agnostic by design** — it contains no personal data and ships ready to use. The `<placeholders>` are `[company]` / `[focus_company]` slots the interviewer fills with the role under test. Keep the per-entry format (Primary / Follow-ups / Looking for / red flags) and the changelog; grow the bank over time via your interviewer agent.

**Owner:** the `product-sense-pm-interviewer` subagent (`.claude/agents/product-sense-pm-interviewer.md`) sources questions from here and maintains it.
**Maintained by:** the interviewer agent — it may add or refine questions from web research or post-session reflection, logging each change in the changelog at the bottom.

## What this file is (and isn't)

A **candidate-agnostic** bank of expert product-sense interview questions, covering the product-sense competencies of Axis 1 from [`competency-map.md`](competency-map.md): **1.1 JTBD / user research, 1.2 prioritization + tradeoffs, 1.3 strategy / vision, 1.4 execution / shipping, 1.8 customer obsession / dogfooding.** (1.5 exec comms and 1.7 XFN leadership live with the behavioral interviewer; 1.6 metric design lives with the analytics interviewer.)

It contains **no** information about any specific candidate. The *skill* of probing where a candidate is thin lives in the interviewer persona, not here.

**How the interviewer uses it:** pick a primary question for the competency under test, ask it cold, then follow the answer down the **follow-up tree** (or improvise an equally good probe). Trees are *directions an expert digs*, not a script. Meandering is expected.

**Calibration:** all questions target the **Senior+ PM** bar, scored against [`mock-interview-rubrics.md`](mock-interview-rubrics.md) (Rubric A — product sense). Two cross-cutting senior tells the interviewer should hunt for on *every* answer: (a) **number discipline** — estimates with stated method, not "high/medium/low"; (b) **company specificity** — "this company's answer," not a generic one.

**Format per entry:** Primary · Follow-ups · Looking for / red flags.

---

## The canonical round shape (4-phase spine)

A real product-sense round is usually **one broad "design / improve X" prompt walked through four phases on the clock** — not five disconnected questions. The interviewer opens with a broad prompt (below), then drives the candidate through the spine, using the competency trees (1.1–1.8) as the *deep-probe directions within each phase*.

| Phase | Time | What it is | Maps to |
|---|---|---|---|
| **0. Setup & assumptions** | ~3m | clarify the prompt, state 3–4 *specific* contextual assumptions, lay out a game plan, check in | (framing) |
| **1. Product motivation** | <5m | why this product, why this company, the goal/mission — **no solution-jumping** | 1.3 strategy |
| **2. Segmentation** | <10m | map the ecosystem, pick a focus, define **MECE segments by motivation/behavior (not demographics)**, build a vivid persona | 1.1 JTBD |
| **3. Problem identification** | <10m | user journey → problems (obstacles, not needs) → prioritize by **frequency × severity** | 1.1 / 1.4 |
| **4. Solution development** | <10m | 2–3 *genuinely competing* options → pick one via tradeoffs → V1 + risks (**name risks unprompted**) | 1.2 prioritization |

**The high-confidence markers** (what moves a 4 → 5): calls out **risks unprompted**, reasons about **technology fit** for the problem, and reads as a **creative innovator** — not just more structure. Reward a **verbal checkpoint at every phase transition** ("shall I go deeper here or move on?"). The answer should **end where it began** — close the loop back to the goal sentence set in phase 1.

---

## 1.1 — JTBD probing / user research  [W: H]

**Primary:** "Pick a product you know well and improve it. Start by telling me whose job you're solving and what that job actually is."

**Follow-ups:**
- "That's a feature. What's the underlying *job* the user is hiring it to do — functional, emotional, social?"
- "How did you learn that's the real job? Walk me through the research loop you'd run, not just 'talk to users.'"
- "What would a user *say* they want here that would lead you astray if you took it literally?"
- "Which competitor is doing this job badly — and is that your wedge?"

**Looking for / red flags:** frames around a job, not a demographic or a feature; can describe a concrete discovery loop and push past the stated ask to the latent need. Red flag: feature-list thinking; "I'd survey users" with no hypothesis; segments by age/gender/income at a senior bar.

---

## 1.2 — Prioritization + tradeoffs  [W: H]

**Primary:** "You have three features and only enough engineering for one this quarter. Walk me through how you choose."

**Follow-ups:**
- "Put numbers on it — reach, impact, confidence, effort. Where's your confidence weakest and why?"
- "Defend the two you *cut*. What does cutting each one cost?"
- "What would have to be true for your #2 to jump to #1?"
- "How do you handle the stakeholder whose feature you cut?"

**Looking for / red flags:** defends the *cut*, not just the pick; numbers with stated assumptions and confidence levels; names opportunity cost. Red flag: RICE as a label with no reasoning behind the numbers; only justifies the chosen item; "high/medium/low."

---

## 1.3 — Product strategy / vision  [W: H]

**Primary:** "Where does [company / product surface] win in 18 months — and where could it lose?"

**Follow-ups:**
- "Name the one bet you'd make and the one thing you'd deliberately *not* invest in to fund it."
- "What's the real failure scenario — not a token risk, the one that actually keeps you up?"
- "A competitor just made [a plausible move]. Do you respond, and how? Is do-nothing on the table?"
- "Build-vs-buy on a core capability here — which, and what's the deal-breaker factor?"

**Looking for / red flags:** SCQA-style structure; an explicit tradeoff (what you won't do); a real, non-fanboy failure scenario; names the deal-breaker factor up front. Red flag: all upside no risk; vision with no funding tradeoff; can't argue against the obvious move.

### 1.3b — Product strategy / vision *(leap-of-faith conviction)*  [W: H]

**Primary:** "You have a high-conviction idea for a product that has no direct user precedent and is difficult to A/B test. You have no hard data to prove your case. How do you build the narrative? What 'tea leaves' — qualitative signals, proxy data, tech trends — would you gather and weave together to make a compelling argument for this leap of faith?"

**Follow-ups:**
- "Name the specific qualitative signals — and *how* you'd gather them. Not 'talk to users': what would you watch people do, what workaround are they hacking together today that tells you the latent demand is real?"
- "What proxy or analogous-product data would you point to? What adjacent behavior or comparable product's adoption curve stands in for the data you can't have yet?"
- "Make the *why now* argument. What tech or market trend just crossed a threshold that makes this possible today when it wasn't 24 months ago — and why does that timing matter?"
- "What's the single biggest assumption this whole bet rests on? Design the *smallest testable bet* that de-risks it — what's the cheapest experiment that moves your conviction, and what result would make you walk away?"
- "Put a number on the upside if you're right — what's the method, and how confident are you in it?"
- "Make this *this company's* bet, not a generic one — why is this company uniquely positioned to make it, and who'd beat us to it?"

**Looking for / red flags:** builds conviction from a *woven* set of signals — observed workarounds/qualitative behavior + an analogous-product proxy + a sharp why-now — and pairs the story with a plan to de-risk: names the load-bearing assumption and the smallest experiment that tests it, plus a kill-condition. Treats it as a *calculated* risk, not blind faith; the narrative inspires belief AND has an off-ramp. Red flag: demands A/B or hard data that cannot exist for a no-precedent bet; no framework for building conviction without data ("I'd wait for data"); pure storytelling with no plan to de-risk or any falsifiable test; can't name what would change their mind; generic vision untethered from this company's right-to-win.

---

## 1.4 — Execution / shipping discipline  [W: H]

**Primary:** "You're handed an ambiguous mandate and a hard deadline, no playbook. How do you get something real shipped?"

**Follow-ups:**
- "What ships in the first two weeks, and why that?"
- "How do you decide what to cut to hit the date — and how do you say no to the thing you cut?"
- "What's your operating cadence — how does the team stay aligned and how do you catch slippage early?"
- "Tell me about the moment you'd choose 'good enough now' over 'great later' — and when you wouldn't."

**Looking for / red flags:** bias to a shipped artifact on a short cadence; a concrete forcing function (e.g. weekly visible progress); principled scope-cutting. Red flag: "we'd plan it out"; no cadence; quality-vs-speed answered as a platitude.

---

## 1.8 — Customer obsession / dogfooding  [W: H]

**Primary:** "How do you stay close enough to users to have real product instinct — and do you use your own product?"

**Follow-ups:**
- "Give me a specific thing you learned from direct user contact that the metrics had hidden or misclassified."
- "If you dogfood, what did using it daily teach you that user interviews didn't?"
- "How often is 'close to users' — daily, quarterly? What does the cadence actually look like?"
- "How do you keep one loud user from over-steering the roadmap?"

**Looking for / red flags:** concrete contact cadence + a specific instinct that came from it; distinguishes felt usage from dashboard reads; guards against n=1 over-steer. Red flag: "we do quarterly research"; no personal usage; conflates support tickets with obsession.

---

## Broad design prompts (the real round openers)

These are the prompts a PS round actually *opens* with. Ask one cold, then drive the **4-phase spine** above, branching into the 1.1–1.8 trees as the candidate moves through motivation → segmentation → problem → solution. Swap `[company]` to the role's `[focus_company]`.

- "**Design a product for [an underserved segment] at [company].**" *(e.g. design something for small-business owners; for first-time creators on a content platform.)*
- "**Improve [an existing surface] at [company].**" *(e.g. improve onboarding for new customers; improve the home feed for lapsed users.)*
- "**What would you build for [company] to win [an emerging space]?**" *(e.g. agents, the creator economy, payments.)*
- "**Pick a product you love and 10x it for one specific user.**" *(candidate's choice — tests whether they can self-source a sharp JTBD.)*
- "**[company] just acquired / launched [X]. What's the first product you ship on top of it, and for whom?**"

**Looking for / red flags:** runs the full arc with a checkpoint at each transition; commits to one segment, one problem, one solution **out loud**; the options in phase 4 genuinely compete (so the pick is a real decision); closes back to the phase-1 goal; surfaces ≥1 risk unprompted. Red flag: lists features without a spine; segments by demographics; "solutions" are complementary features that ship together (dodges the choice); never names a risk.

---

## When the prompt is far from home (niche-domain calibration)

A senior signal is **how the candidate handles a domain they've never touched** — not domain knowledge itself. Ask one of these and grade the *handling*, not the domain expertise.

- "**Design a product for [tourism operators / general contractors / commercial fishing fleets / hospital schedulers].**" *(deliberately outside a PM's likely background.)*

**The handling protocol to reward (this IS the rubric here):** (1) **states expertise level honestly up front** — "I haven't worked in construction; I'll reason from first principles and user logic"; (2) **announces the structure before walking it** — structure transfers across any domain; (3) **scopes aggressively** — "can I focus on indoor renovation only?" (scoping is signal, not weakness). Red flag: bluffs domain fluency they don't have; freezes; no scoping; can't transfer the spine to unfamiliar ground. *(If a domain is genuinely unworkable, asking the recruiter for a re-run is a legitimate last resort — but that's a post-interview move, not an in-room one.)*

---

## How a session uses this

1. Interviewer opens with a **broad design prompt** (or a competency Primary), then drives the **4-phase spine**, branching into the competency trees as the candidate moves through it.
2. Follows the answer down the **Follow-up** tree (or improvises a better probe), hunting for number discipline + company specificity throughout, and rewarding a checkpoint at each phase transition.
3. Uses **Looking for / red flags** + [`mock-interview-rubrics.md`](mock-interview-rubrics.md) (Rubric A) to calibrate whether the answer would pass a real loop, and closes with the `X.X/5` + **Hire / No-Hire / Additional-Round** verdict and per-phase reads.
4. Post-session or via web research, the interviewer may add/refine questions — logged below.

---

## Changelog (interviewer-maintained)

| Date | Change | Source |
|---|---|---|
| `<YYYY-MM-DD>` | Initial bank. 5 product-sense competencies (1.1/1.2/1.3/1.4/1.8), primary + follow-up trees, plus the number-discipline / company-specificity meta-rules. | reflection |
| `<YYYY-MM-DD>` | EXAMPLE: Added 1.3b — Product strategy / vision *(leap-of-faith conviction)*: building a narrative for a no-precedent, hard-to-A/B-test bet via "tea leaves" (qualitative signals, proxy data, why-now trends) + smallest testable bet to de-risk. New entry; existing 1.3 primary left intact. | `<source>` |
| `<YYYY-MM-DD>` | EXAMPLE: Added the **4-phase round shape** (setup → motivation → segmentation → problem → solution, with time budgets + high-confidence markers), a **broad design prompts** section (the real round openers), and a **far-from-home niche-domain** section (state-expertise / announce-structure / scope-aggressively handling protocol). Pointed calibration at `mock-interview-rubrics.md` (Rubric A). | `<source>` |
