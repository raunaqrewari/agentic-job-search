<!-- last-refreshed: <YYYY-MM-DD> -->

# Competency Map

> **TEMPLATE.** This is a **skeleton**, not a finished map. Keep the Axis 1–4 structure, the competency rows + IDs (1.1, 1.6, 3.2 …), and the H/M/L weight scheme — they show you *how* a competency map works. Replace every `<placeholder>` / `EXAMPLE:` with your own evidence, coverage, and the verbatim phrasing you pull from real JDs. **This taxonomy is opinionated toward an AI-native PM role; it is not a fixed taxonomy — adapt the axes, rows, and weights to your discipline.**

**Maintenance:** You maintain this map by hand — add a competency row or bump a weight when a target JD emphasizes something not yet captured. Keep the structure + weights candidate-agnostic; put your own evidence/coverage in the cells.
**Source authority:** This is the single source of truth for what to prep against. The prep audit, curriculum, stories index, and talking-points all read from this file.

---

## How to read this

This map answers: **what does a Senior+ PM in your target discipline need to bring to the table, across all axes, given how the role is being reshaped right now?** The version below is built for an **AI-native PM** search; rework the axes for yours.

Four axes (AI-native-PM example):
1. **Classical PM craft** — table-stakes; assumed by every JD.
2. **Behavioral / leadership** — the behavioral clusters, weighted by recurrence in your actual target JDs + industry sources.
3. **AI-native craft** — the layer now required in Tier-1 AI-product JDs.
4. **Code-writing / shipping fluency** — the most visible delta in AI-PM hiring.

**Sources spanned:** `<EXAMPLE: N actual pipeline JDs + the industry sources / workshops / writers you trust for this discipline. List them at the end so weights are traceable.>`

**How to use this map:**
- Current coverage against each row is canonical in your `stories/README.md` coverage table; the prep audit reads that table and derives recommendations.
- STAR-story drafting picks which behavioral cluster to fill next based on the weight column.
- Resume positioning + cover-letter language pulls from the verbatim phrasing you record under each competency.
- Course/learning recommendations target the specific gaps you surface.

---

## Axis 1 — Classical PM craft (table-stakes)

Necessary-but-not-sufficient. Every JD assumes them. They get evaluated through product-sense / strategy / execution interviews, not behavioral.

| # | Competency | What it means | Where the bar is for Senior+ |
|---|---|---|---|
| 1.1 | **JTBD probing / user research** | Pushing past stated asks to root motivations; designing discovery loops. | Frame every initiative around a specific job; "talk to users" is daily, not quarterly. |
| 1.2 | **Prioritization + tradeoffs** | RICE / WSJF / cost-of-delay / first-principles ranking. | Defend the cut item, not just the picked item. |
| 1.3 | **Product strategy / vision** | Multi-quarter framing; market shape; differentiation. | One-page strategy doc a CEO would forward. |
| 1.4 | **Execution / shipping discipline** | Roadmap → milestones → ship → iterate. | Series of shipped artifacts with measurable impact, not "we planned X." |
| 1.5 | **Stakeholder + exec comms** | One-pagers, decks, async writeups, exec-readable. | Can compress a 30-min discussion to a 200-word memo without losing nuance. |
| 1.6 | **Metric design / instrumentation** | Picking the right metric; instrumenting to measure it; resisting metric gaming. | Owns the goal metric; argues against vanity metrics; can read a dashboard cold. |
| 1.7 | **Cross-functional leadership** | Working through design, engineering, data, sales, support. | "Single-threaded owner" of a workstream; influences without formal authority. |
| 1.8 | **Customer obsession / dogfooding** | Direct contact with users; using own product daily. | `<EXAMPLE: a JD-verbatim phrase you keep seeing, e.g. "regularly use your own products.">` |

---

## Axis 2 — Behavioral / leadership (clusters, weighted)

The behavioral clusters you prep STARs against. The **weight column** is computed from frequency of recurrence across your pipeline JDs + industry sources.

Weight scale: **H** = surfaces in 4+ sources; **M** = 2-3 sources; **L** = 1 or fewer (still ask-able but less likely on a Tier-1 screen).

| # | Cluster | Weight | Why this weight | Your coverage (existing STARs) |
|---|---|---|---|---|
| 2.1 | **Leadership — earn trust, take ownership** | **H** | `<placeholder: which JDs / sources drive this weight>` | `<placeholder — Strong / Partial / Gap + story anchor>` |
| 2.2 | **Conflict resolution** | **H** | `<placeholder>` | `<placeholder>` |
| 2.3 | **Drive / ownership / preventing failure** | **H** | `<placeholder>` | `<placeholder>` |
| 2.4 | **Grit — deliver under ambiguity/scarcity** | **H** | `<placeholder>` | `<placeholder>` |
| 2.5 | **Decision-making with incomplete data** | **H** | `<placeholder>` | `<placeholder>` |
| 2.6 | **Stakeholder management** | **M** | `<placeholder>` | `<placeholder>` |
| 2.7 | **Failure / product that didn't work** | **M** | `<placeholder>` | `<placeholder>` |
| 2.8 | **Most significant accomplishment** | **M** | `<placeholder>` | `<placeholder>` |
| 2.9 | **Introspection — self-aware of weaknesses** | **M** | `<placeholder>` | `<placeholder>` |
| 2.10 | **Supporting people / adapting leadership style** | **L** | `<placeholder>` | `<placeholder>` |

**Behavioral coverage today:** `<EXAMPLE: strong on 2.1/2.4/2.5; thin on 2.2/2.3/2.6; missing on 2.7/2.8/2.9.>`

---

## Axis 3 — AI-native craft (the new layer)

The layer that didn't exist a few years ago. Each row's **verbatim phrasing** column is the actual language to reuse in resume bullets, cover letters, and interview talking points — fill it from your real JDs.

| # | Competency | What the PM owns | Verbatim phrasing from your sources |
|---|---|---|---|
| 3.1 | **AI product sense** | Knowing what models can do, where they fail, designing within those constraints. | `<placeholder: e.g. "AI product sense"; "managing ambiguity in non-deterministic systems">` |
| 3.2 | **Evals as product spec** | Designing rubrics, golden datasets, regression suites; defining "good" before shipping. | `<placeholder: e.g. "behavior specs not feature specs"; "grounded answer quality">` |
| 3.3 | **Agent design / orchestration** | Planning vs reactive, tool selection, multi-agent patterns, single-threaded vs orchestrator. | `<placeholder: e.g. "agentic tools, workflow automation"; "MCP-based actions and connectors">` |
| 3.4 | **RAG & grounding** | Retrieval architecture; citation surfacing; reindexing cadence; hallucination management. | `<placeholder: e.g. "prompt flows and retrieval strategies"; "grounded answer quality">` |
| 3.5 | **Prompt engineering ownership** | Prompts as PRDs; versioning; eval-driven iteration; system-prompt design. | `<placeholder: e.g. "prompts as PRDs"; "prompt flows">` |
| 3.6 | **Model economics / cost-quality-latency** | Owns the cost/quality/latency dial; model routing; the inference trilemma. | `<placeholder: e.g. "routing decisions trade off cost, quality, and latency">` |
| 3.7 | **Data flywheels** | Telemetry → eval set growth → finetuning → improved model → repeat. | `<placeholder: e.g. "tracking adoption, quality, and business impact">` |
| 3.8 | **Safety, governance, red-teaming** | AUP, jailbreak surfaces, PII handling, audit trails, human-in-loop checkpoints. | `<placeholder: e.g. "governance, failure modes, human review">` |
| 3.9 | **Forward-deployed PM mindset** | Embed with customers; observe usage; ship in customer environments; control narrative. | `<placeholder: e.g. "developing customer instinct by being in the field">` |

---

## Axis 4 — Code-writing / shipping fluency

The most visible delta: the expectation has hardened from "PMs should be technical" into "PMs should ship working prototypes themselves." Tier-1 JDs now name specific tools — record the ones yours name.

| # | Competency | What it means | Verbatim phrasing |
|---|---|---|---|
| 4.1 | **AI-assisted code authoring** | Cursor, Claude Code, Copilot fluency to read + write code. | `<placeholder: e.g. "proficiency with AI tools like Cursor and Claude Code">` |
| 4.2 | **Rapid prototyping with low-code AI tools** | v0, Bolt, Replit, Lovable to take an idea to a working demo in hours. | `<placeholder: e.g. "use AI tools to iterate swiftly / build demos at high velocity">` |
| 4.3 | **API + integration fluency** | Comfort reading API docs, designing data flows, choosing platforms. | `<placeholder: e.g. "comfort working with APIs, integrations, data access patterns">` |
| 4.4 | **PRs / read code / give technical feedback** | Read engineering output; spot architectural issues; give actionable feedback. | `<placeholder: usually implicit in "embedded PM" framing — record where you see it>` |
| 4.5 | **Demo as PRD** | Working prototype replaces the spec doc as the source of truth for what to build. | `<placeholder: e.g. "candidates who can show a working prototype outperform those who can only describe one">` |

---

## Per-competency weighting + your coverage

Compact view. **W** = weight (H/M/L); **JD** = appears in pipeline JDs (Y/N); **Cov** = your current coverage (Strong / Partial / Gap); **Story anchor** = which existing or planned STAR is the natural vehicle.

EXAMPLE rows — replace with your own (one per competency you're tracking):

| # | Competency | W | JD | Cov | Story / artifact anchor |
|---|---|---|---|---|---|
| 1.1 | JTBD probing | H | Y | `<Strong/Partial/Gap>` | `<EXAMPLE: STAR #X — user-research story>` |
| 1.4 | Execution/shipping | H | Y | `<...>` | `<EXAMPLE: STAR #X — 0-to-1 launch>` |
| 2.2 | Conflict resolution | H | Y | `<...>` | `<EXAMPLE: planned STAR — conflict you owned>` |
| 3.1 | AI product sense | H | Y | `<...>` | `<EXAMPLE: an AI feature you scoped>` |
| 3.2 | Evals as product spec | H | Y | `<...>` | `<EXAMPLE: an eval rubric you built>` |
| 4.1 | AI-assisted code | H | Y | `<...>` | `<EXAMPLE: a project you built this way>` |
| … | `<add a row per tracked competency>` | | | | |

**Pattern (write your own once filled):** `<EXAMPLE: a 2-3 sentence honest read of where coverage is strong, where the named gaps are, and which ones are next on the roadmap. Be specific about scope so it stays honest — e.g. "single-domain, human-in-the-loop, not a deployed multi-agent service.">`

---

## Course / learning recommendations (ranked, with decision rule)

Target the specific gaps you surfaced above. EXAMPLE structure — fill with the courses/resources relevant to *your* discipline and gaps:

| # | Course / resource | Format / time / cost | Decision rule — take if… |
|---|---|---|---|
| 1 | `<EXAMPLE: a free workshop series for your discipline>` | `<format; cost>` | `<EXAMPLE: take the 5-6 specific ones that hit competencies X, Y, Z — not the whole catalog.>` |
| 2 | `<EXAMPLE: a credentialed certification>` | `<cohort; cost; capstone>` | `<EXAMPLE: take if you want a third-party credential artifact for resume + LinkedIn.>` |
| 3 | `<EXAMPLE: a hands-on technical short-course set>` | `<self-paced; cost>` | `<EXAMPLE: take 2-3 picks that close a specific technical gap.>` |

**Recommendation order:** `<EXAMPLE: start free; add a paid credential only if a screen later needs one. Defer paid cohorts until you have offer signal in hand.>`

---

## What's table-stakes vs what's new (the AI-era delta)

A useful framing to revisit each refresh — fill from your sources:

**Was table-stakes before; still is:** `<EXAMPLE: JTBD probing, prioritization, exec comms, metric design, XFN leadership; all behavioral clusters.>`

**Newly table-stakes:** `<EXAMPLE: AI product sense (3.1); evals discipline (3.2); AI-assisted code authoring (4.1); rapid prototyping (4.2).>`

**Still differentiating (bar is moving):** `<EXAMPLE: agent design (3.3); forward-deployed mindset (3.9); demo-as-PRD (4.5).>`

**Soft-skill differentiator:** `<EXAMPLE: the thesis you've adopted about which skills AI disrupts least — and why that means certain stories carry more signal now.>`

---

## Sources

List every source so the weights are traceable.

**Pipeline JDs (verbatim source):**
- `<EXAMPLE: [Role @ Company] — the verbatim phrases it drove (link)>`

**Industry research:**
- `<EXAMPLE: [Author / piece] — the thesis it contributed (link)>`

**Courses:**
- `<EXAMPLE: [Course] (link)>`

---

## Maintenance

- Re-evaluate weights periodically based on new JDs added to `queue.md` or `applications/tracker.md`.
- Add new Axis-3 (or discipline-specific) competency rows as evidence accrues.
- Behavioral cluster weights (Axis 2) should stabilize quickly — they're tied to evergreen interview formats.
