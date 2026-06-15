# Prioritization Criteria

> **TEMPLATE.** Replace every `<placeholder>` and `EXAMPLE:` line with your own data. Keep the tier + rank scoring *framework* (it's domain-agnostic — that's the reusable part); only the user-specific *content* (your focus, domains, filters) becomes yours to fill in.

The living definition of what makes a role worth pursuing. **Both the source/pull step (deciding what to surface and save) and the draft step (deciding which roles to tailor for) read this.**

This document is **co-authored**: you set direction in `## Current focus`; the agent maintains `## Observed patterns` and `## Anti-patterns` from signals; `## Feedback log` is append-only audit.

**How tiering works:** a role first passes **hard filters** (gates), then gets a **tier** from your **Demonstrated-domain match** (Layer 3 — the judgment gate: *can I win this?*), then a **0–100 rank score** (Layer 4 — transparent weighted dimensions) that orders roles *within* a tier and sets how much effort to spend. **The rank score never overrides the gate.**

---

## Current focus (you set, agent reads)

**Tier is gated by ONE thing: Demonstrated-domain match (can-I-win / competitiveness).** Where you *want* to go (Ideal direction) does NOT gate the tier — it drives the **rank score + daily-slate order** (desirability / how-hard-to-pursue). A great-fit role that isn't your dream direction is still Tier 1; a thrilling aspirational role with no demonstrated-domain overlap is still Tier 3 Skip.

> **Why split this way:** Demonstrated answers *can I win?* (competitiveness → gates the tier). Ideal answers *do I want it?* (desirability → drives rank + which-to-do-today). Keeping aspiration out of the gate stops a strong, winnable role from being demoted just because it isn't labeled with your dream keyword, and stops an exciting-but-unwinnable role from being over-prioritized.

### Layer 1 — Ideal direction (where you want to go) — a RANK input, not a tier gate

**Role of this layer:** desirability. It sets the **rank score + daily-slate order**, NOT the tier. List your aspirational bands in priority order (highest pull first).

EXAMPLE bands (replace with yours):
1. `<EXAMPLE: AI-native product roles — shipping AI to real users>` — your strongest pull.
2. `<EXAMPLE: 0-to-1 / first-PM-on-a-workstream roles>`
3. `<EXAMPLE: senior PM at high-leverage SaaS / enterprise / fintech>`

### Layer 2 — Demonstrated domains (what JDs must match against)

Imported from `${WORKHISTORY_DIR}/synthesis/positioning.md` → `## WHAT — Domain expertise`. Ranked by tenure + depth. JDs are scored on which demonstrated domain their *primary* product area matches.

> **Keep in sync:** when your positioning sharpens a domain, re-derive this layer **and** `discovery.md`'s keyword set (surface the diff for review, never silent).

| Rank | Domain | Tenure | JD-phrase matches |
|---|---|---|---|
| D1 | `<EXAMPLE: Analytics, reporting & data products>` | `<3+ yrs (deepest)>` | `<"Data products," "Analytics PM," "BI/Reporting products">` |
| D2 | `<EXAMPLE: Enterprise / internal tools>` | `<4+ yrs>` | `<"Internal tools PM," "Enterprise PM," "B2E," "Productivity tools">` |
| D3 | `<EXAMPLE: AI / ML products>` | `<1+ yr deep>` | `<"AI PM," "LLM products," "Applied AI," "agentic products," "LLM evals">` |
| D4 | `<your 4th domain>` | `<tenure>` | `<JD phrases>` |
| D5 | `<your 5th / older domain>` | `<tenure>` | `<JD phrases>` |

`<Note which are strong-demonstrated vs adjacent/older.>`

### Layer 3 — Tier logic (gated by Demonstrated match ONLY)

Tier = **strength of the Demonstrated-domain match** (Layer 2), bounded by the hard filters. Ideal direction (Layer 1) does NOT enter here — it enters the rank (Layer 4).

| Tier | Demonstrated-domain match (the gate) |
|---|---|
| **Tier 1** (rank 8–10) | **Strong** — the JD's *central* product area = a demonstrated domain **AND** no *central* stated requirement you plainly lack. (Passes hard filters.) |
| **Tier 2** (rank 5–7) | **Adjacent OR caveated** — domain is 1 hop from a demonstrated domain, **OR** a strong match weakened by a real drag (a central preferred-requirement gap, an off-by-one seniority band, or a stacked location penalty). |
| **Tier 3 Skip** (rank 3–4) | **No domain overlap** — however aspirational the company/direction, the JD's central area matches no demonstrated domain. |
| **Skip** (rank 1–2) | Fails any hard filter (discipline / seniority / non-US / cross-time-zone). |

**Crucial rule:** **Experience match gates the tier; aspiration does not.** A strong-domain role you find boring is still Tier 1; a thrilling role with no demonstrated-domain overlap is still Tier 3 Skip. Excitement and ideal-direction set the **rank + which-N-today slate**, never the tier.

**Watch for tier inflation:** if your demonstrated domains are broad, "strong" must mean the JD's *central* area (not a tangential mention) + no central req-gap. The **rank score + daily top-N slate** do the sharp prioritization within Tier 1.

**Location tier-cap (optional, set if relevant):** location can *cap the tier*, not just dent the rank. `<EXAMPLE: Tier 1 requires <home-metro>-commutable OR fully Remote-US; a role requiring regular in-person presence in another metro caps at Tier 2 regardless of domain match.>` Non-US / onsite-only-not-commutable still fails the hard filter (Skip). The Layer-4 location penalty still orders roles *within* a tier; the cap is a tier-level rule on top of it.

### Hard filters (no role passes if any fails)

- **Discipline:** `<EXAMPLE: Product Manager only. Auto-skip Program / Project / Technical-Program-Manager and "PM"-titled-but-actually Product-Marketing / Product-Ops roles.>`
- **Seniority:** `<EXAMPLE: Senior / Staff / Principal / VP. Not entry or mid-level IC.>`
- **Location:** `<EXAMPLE: US-based (remote OR commutable). Only non-US, or onsite-only with no remote and not commutable, fails here.>`
- **`<EXAMPLE: No heavy cross-time-zone coordination — skip roles whose core is bridging a large time-zone gap with routine off-hours async.>`**
- Not in your "won't work for" list (see Anti-patterns below).

### Layer 4 — Rank score (0–100; orders roles *within* a tier and sets effort)

The tier gate (Layer 3) decides *whether* to pursue; the rank score decides *how hard*. **Score never overrides the gate.** Score each dimension 0–5, × weight, sum to 0–100; then subtract the location penalty.

> Adjust the weights to your search. The defaults below put the heaviest weight on your differentiator and domain depth.

| Dimension | Wt | 5 = | 0 = |
|---|---|---|---|
| **Differentiator match** — JD rewards your rarest, hardest-to-copy edge | 25 | JD explicitly centers your differentiator | no differentiator hook |
| **Domain depth** — how central the matched demonstrated domain is | 20 | primary domain = D1 (your deepest) | only D5 / barely adjacent |
| **Ideal-band fit** — strength of match to your Layer-1 bands | 15 | dead-center your top band | weak single-band edge |
| **Comp** vs your target (weighted, **never a gate**) | 12 | at/above target | well below (still surfaces) |
| **Company quality/trajectory** (stage, valuation, product-led, etc.) | 12 | hits all your soft prefs | hits none |
| **Warm path / actionability** (recruiter contact, referral, inbound) | 10 | active recruiter or strong referral | cold apply only |
| **Excitement / intrinsic pull** ("this jumped out") | 6 | "I want this" | indifferent |
| **Location penalty** (subtract) | −0…−15 | home/remote = 0; other-metro = −6; onsite-only-far = −15 | — |

**Standing weight adjustments** (fold in confirmed patterns here so you don't re-type them every pull):
- `<EXAMPLE: JDs that center your standout differentiator → Differentiator match = 5.>`
- `<EXAMPLE: roles at the intersection of two of your strong domains → Domain depth + Ideal-band both high.>`

### Effort allocation (tier + score)

| Tier + score | Effort |
|---|---|
| Tier 1 & score ≥ 80 | Full: tailored resume + cover + warm-intro outreach |
| Tier 1 & score 65–79 | Tailored resume + light outreach |
| Tier 2, or Tier 1 < 65 | Easy-apply / flagship resume; deep-tailor only if a warm path exists |
| Tier 3 / Skip | Don't apply (log + move on) |

---

## Observed patterns (agent-maintained, updated from signals)

What the agent learns by watching what you actually save, un-save, and react to. Updated after each pull if new signals arrived.

> **Two-sided learning:** confirmed patterns update **both** this file (so the agent *judges* better) **and** `discovery.md`'s query set (so it *finds* better). Tracker-outcome signals (a role reaching screen/onsite) weigh more than a save. Guardrails: **≥2 data points before any rule change; never overwrite Current focus; log every change in the Feedback log.**

### Signals being tracked

| Signal | What it means | Weight |
|--------|---------------|--------|
| You manually saved a role | Strong positive — amplify this attribute pattern | High |
| You un-saved a role the agent had saved | Strong negative — agent misread the criteria | High |
| You wrote feedback in this file or in chat | Direct correction — applies immediately | Highest |

### Patterns observed so far

_(none yet — the agent populates this after pulls)_

Format when populated:
`- {YYYY-MM-DD}: {N saved} roles share {pattern}; weighting +{small/medium}. Source rows: {ids}.`

---

## Anti-patterns (things to reject without scoring)

_(none yet)_

Format: `- {pattern}: {explanation}. Triggered by: {un-save count or feedback}.`

EXAMPLES of what might land here: specific companies you won't work for; role types that look like fit but aren't (e.g., "Product Marketing Manager" titled as PM); industries to avoid; deal-breaker work conditions.

---

## Feedback log (append-only)

Chronological audit of what changed in this file and why. Every signal-driven update gets logged here.

| Date | Signal | Change made |
|------|--------|-------------|
| `<YYYY-MM-DD>` | Initial setup | File created from template; current focus + hard filters filled in from `${WORKHISTORY_DIR}/synthesis/positioning.md`. |
