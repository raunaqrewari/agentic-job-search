# Mock-interview question bank — Axis 1 (product analytics)

> **TEMPLATE.** This bank is **candidate-agnostic by design** — no personal data; it ships ready to use. Keep the per-entry format (Primary / Follow-ups / Looking for / red flags), the 4-part AT spine, and the changelog; grow it over time via your interviewer agent.

**Owner:** the `product-analytics-pm-interviewer` subagent (`.claude/agents/product-analytics-pm-interviewer.md`) sources questions from here and maintains it.
**Maintained by:** the interviewer agent — it may add or refine questions from web research or post-session reflection, logging each change in the changelog at the bottom.

## What this file is (and isn't)

A **candidate-agnostic** bank of expert product-analytics interview questions, covering **1.6 metric design / instrumentation** from [`competency-map.md`](competency-map.md) plus the analytics-case archetypes that show up on data-heavy PM loops: **metric-drop debugging, experimentation / A-B, funnels, retention, root-cause.**

It contains **no** information about any specific candidate. The probing skill lives in the interviewer persona, not here.

**How the interviewer uses it:** ask a primary cold, then follow the answer down the **follow-up tree**. For diagnostic cases especially, push the candidate to **state hypotheses before pulling data** and to name what would confirm/refute each.

**Calibration:** **Senior+ PM**, scored against [`mock-interview-rubrics.md`](mock-interview-rubrics.md) (Rubric B — analytics / AT). Cross-cutting tells to hunt for: **number discipline** (state MDE, baseline, sample sizing — not "I'd run a test"); **resists vanity metrics** (quality/retention over DAU); **structured before tactical** (a hypothesis tree before "send more emails").

**Format per entry:** Primary · Follow-ups · Looking for / red flags.

---

## The canonical round shape (Analytical Thinking spine)

A full AT round is **one product** walked through four parts on the clock. Spine: **Problem space → Mission → Goals → Sub-goals → Metrics (incl. NSM) → Tradeoff.** The interviewer paces it (often badly — the candidate should drive: *scope it · signpost it · pace it · land it*).

| Part | Time | What it tests | Watch for |
|---|---|---|---|
| **1. Product rationale** | 6–7m | deep read of the problem space (B2B/B2C, stage, competitors); stakeholders + their JTBD; **value to the company**, not just the user; cut scope deliberately | rationale is a *tax* — stay tight to protect metrics time |
| **2. Goal setting** | 5–7m | plain-English goals **specific to this product** (not generic acquisition/retention/engagement); actionable sub-goals | **litmus test: one org pillar could own & move the goal** |
| **3. Measuring metrics** | 10–12m | behavior→metric via a short user-journey; precise definitions; the right NSM + guardrails | **the core — slow down here** |
| **4. Tradeoff** | ~10m | identify the tradeoff, weigh short + long term, decide without all the info | RCA vs tradeoff are different questions — don't confuse them |

*A "Product Prioritization" loop is a PS+AT hybrid — ask the recruiter the format so the candidate knows how to split time.*

---

## 1.6 — Metric design / instrumentation  [W: M]

**Primary:** "You're launching a new feature. What's the single metric that proves it's winning, and what would you instrument to measure it?"

**Follow-ups:**
- "Why that North Star and not [an obvious vanity metric]? What makes it a *quality* metric?"
- "**Define it precisely.** You said 'active' — what exactly counts? (For a ride-hailing app: opening the app? searching? booking? completing the ride?) A sloppy definition gets punished."
- "Is this metric skewed by a heavy-user tail? **Average vs. median vs. distribution** — which do you report, and why? (For skewed data the average lies.)"
- "If this is a retention/adoption metric, **how** do you measure it — cohort J-curves, N-day (D1/D7/D30), rolling, or unbounded? And at what **frequency** (daily for messaging, weekly/monthly for delivery, annual for taxes)?"
- "Name 1–2 guardrail metrics — what could you break in pursuit of the North Star?"
- "What are the *input* metrics that drive the North Star — the ones the team can actually move week to week?"
- "**Does your NSM measure success for *all* stakeholders, and is it leading not lagging?** You want to know the trend immediately, not a quarter later."
- "What **dimension** would you slice on? (A hardware company's total sales +25% looks great until you slice by device — phones +30%, laptops −10%.) Name 1–2 that reveal what the aggregate hides."
- "Don't skip operational metrics — latency, error rate. Where do those matter here?"
- "**Every metric is gameable.** What happens if someone optimizes this number without moving the underlying value — and how would you catch it?"
- "Do your metrics actually measure whether the **goals** are being hit? (Easy to drift into a laundry list that ties to nothing.)"

**Looking for / red flags:** a quality North Star (leading, all-stakeholder) + guardrails + input metrics + operational metrics; **mathematically precise definitions**; an opinion on avg/median/distribution; retention measured by cohort at the right frequency; deliberate dimension slicing; can articulate the gaming failure mode; **ties every metric back to a goal**. Red flag: picks DAU/vanity; sloppy "active" definition; no guardrails; a 30-metric laundry list with no goal-linkage; reports an average on obviously-skewed data; can't name what drives the NS or what it could break.

---

## Analytics case A — Metric-drop diagnosis  [1.6 + execution]

**Primary:** "A core product's weekly active users dropped 40% last week. Diagnose it."

**Follow-ups:**
- "State your hypotheses *before* you ask for any data. What are the top three, ranked?"
- "For each, what single cut of the data would confirm or refute it?"
- "Is it the metric or the product? How do you rule out an instrumentation/logging change?"
- "New vs. returning, by segment, by platform — which cut do you pull first and why?"
- "You've found the cause. How do you decide whether it's a fire to fight or noise to ignore?"

**Looking for / red flags:** hypotheses before data; an explicit confirm/refute test per hypothesis; checks instrumentation/seasonality before product causes; segments deliberately. Red flag: jumps to "pull all the data"; no ranked hypotheses; forgets the metric itself could be broken.

---

## Analytics case B — Experimentation / A-B design  [1.6 + execution]

**Primary:** "You shipped feature X behind a flag. Design the experiment that tells you whether to roll it out."

**Follow-ups:**
- "What's your primary metric, your guardrails, and your minimum detectable effect — and why that MDE?"
- "What's the unit of randomization, and what breaks if you pick the wrong one?"
- "How long do you run it, and how did you size it?"
- "The result is flat on the primary but positive on a secondary. Ship or not?"
- "What would make you *not* trust a significant result — novelty effect, peeking, leakage?"

**Looking for / red flags:** primary + guardrails + MDE with a reason; correct randomization unit; power/duration reasoning; skepticism about false positives. Red flag: "I'd A/B test it" with no MDE; ignores randomization unit; treats stat-sig as truth.

---

## Analytics case C — Retention / funnel root-cause  [1.6 + execution]

**Primary:** "Week-4 retention is 30% and you want to lift it. Where do you invest?"

**Follow-ups:**
- "Cohort it — where's the biggest drop-off step, and how do you know it's the right one to attack?"
- "Build me the hypothesis tree for *why* users churn at that step."
- "You could send more emails. Why is that the wrong instinct, and what's the root-cause alternative?"
- "How do you separate a value-prop problem from a friction problem from a switching-cost problem?"
- "What's the cheapest test to validate your top hypothesis before you spend eng on it?"

**Looking for / red flags:** cohort → drop-off → hypothesis tree → cheapest test; distinguishes value-prop vs friction vs switching cost; rejects tactic-first ("send emails"). Red flag: proposes tactics before root cause; no cohorting; treats retention as one number.

---

## Analytics case D — Tradeoff / decision under conflicting signals  [AT Part 4]

**Primary:** "You ran an experiment. Metric ABC is up, metric XYZ is down. Walk me through what you do."

**Follow-ups:**
- "First — **is this a tradeoff question or a root-cause question?** Many candidates conflate the two and waste the round. Which is it, and how do you know?"
- "Before deciding: **what was the experiment even testing?** What clarifying questions do you ask before you'll commit?"
- "What's your decision **framework** here — data-driven, principle-driven (e.g. privacy / simplicity / reliability), or mission-driven? Pick one and defend it for *this* call."
- "Name the **short-term *and* long-term** consequences of shipping. (e.g. 'posting drops short-term, but ecosystem trust compounds long-term.')"
- "You don't have all the data and you won't get it. **Make the call** — and tell me what would change your mind. Avoid 'I need more data.'"

**Looking for / red flags:** independently frames it as a tradeoff (and separates that from RCA); asks what the experiment tested before deciding; brings an explicit decision framework; weighs short- *and* long-term; **commits without complete information** and names the falsifier. Red flag: confuses RCA with tradeoff; "I'd need more data to decide"; only short-term thinking; can't pick a framework or commit.

---

## How a session uses this

1. Interviewer picks the competency/case under test, asks the **Primary** cold.
2. For diagnostic cases, force hypotheses-before-data; follow the **Follow-up** tree, hunting for number discipline + vanity-metric resistance + structure-before-tactics. For a full AT round, drive the **4-part spine** (rationale → goals → metrics → tradeoff).
3. Uses **Looking for / red flags** + [`mock-interview-rubrics.md`](mock-interview-rubrics.md) (Rubric B) to calibrate whether it would pass a real loop, and closes with the `X.X/5` + **Hire / No-Hire / Additional-Round** verdict.
4. Post-session or via web research, the interviewer may add/refine questions — logged below.

---

## Changelog (interviewer-maintained)

| Date | Change | Source |
|---|---|---|
| `<YYYY-MM-DD>` | Initial bank. 1.6 metric design + three analytics-case archetypes (metric-drop diagnosis, A-B design, retention/funnel root-cause), plus the North-Star-metric-design framework + number-discipline meta-rule. | reflection |
| `<YYYY-MM-DD>` | EXAMPLE: Added the **Analytical Thinking 4-part spine** (rationale → goals → metrics → tradeoff, with time budgets + the litmus test). Added **Case D — Tradeoff / decision under conflicting signals** (RCA-vs-tradeoff distinction, decision frameworks, short+long-term, decide-without-all-info). Enriched 1.6 with deep metric craft: precise definitions, avg/median/distribution for skew, retention measurement methods + frequency-by-product, dimension slicing, NSM-leading-and-all-stakeholder, gameable metrics, tie-to-goals. Pointed calibration at `mock-interview-rubrics.md` (Rubric B). | `<source>` |
