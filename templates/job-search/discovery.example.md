# Discovery spec — what to GO FIND (role-first)

> **TEMPLATE.** Replace every `<placeholder>` and `EXAMPLE:` line with your own titles and keywords. Keep the role-first *framework* (titles × differentiator keywords × hard-filter facets) and the ATS liveness-check list — those are reusable. Only the example queries are yours to swap.

The executable, **company-agnostic** projection of your priorities into search. Where `priorities.md` decides *whether a role is good* (tier + 0–100 score), this file decides *what to go look for*. Keeping them in one import chain stops "search for X but score for Y" drift.

```
positioning.md   WHAT I can credibly claim         (work-history owns)
 → priorities.md  what's GOOD: tier + 0–100 score   (you + agent co-own)
   → discovery.md what to GO FIND: queries+sources  (agent maintains, you approve)  ← this file
     → queue.md   what was found
```

**Maintained by:** the weekly learning loop — confirmed conversion patterns add/upweight queries; confirmed anti-patterns remove them. Also re-derives when `positioning.md` sharpens a differentiator or surfaces a new domain. Every change is logged in `priorities.md` → Feedback log. **You approve net-new queries** before they go live (see `## Proposed queries`).

**Design rule — role-first, not company-first:** the backbone is the role-attribute query set (titles × differentiator keywords × hard-filter facets). The company list at the bottom is an explicitly-secondary supplement, never the primary discovery path.

---

## Role-attribute query set (live — run verbatim)

**Axes that compose every query:**

- **Titles** (your seniority band — match the discipline gate in `priorities.md`):
  `<EXAMPLE: "Senior Product Manager", "Staff Product Manager", "Principal Product Manager", "Group Product Manager", "VP Product">`
  (Match only your target discipline — e.g. Product-PM only, NOT Program/Project/TPM/Product-Marketing if those are filtered out.)

- **Differentiator keywords** (your proven convergence themes, from the `priorities.md` feedback log + positioning WHAT domains, highest-signal first):
  1. `<EXAMPLE: evals / "AI quality" / hallucination / groundedness>` — your standout differentiator.
  2. `<EXAMPLE: "internal AI" / "employee productivity" / "AI agents">` — a strong recurring theme.
  3. `<EXAMPLE: "AI analytics" / "data products" / "analytics platform">` — your deepest-domain × an aspirational direction.
  4. `<EXAMPLE: agentic / "LLM product" / "applied AI" / GenAI / RAG>`
  5. `<EXAMPLE: "0 to 1" / "founding product manager" / "first product manager">`
  6. `<your domain-4 keywords, e.g. fintech / "spend management" / budgeting>`
  7. `<your domain-5 / multi-persona keywords, e.g. "enterprise SaaS" / "B2B SaaS" / reporting>`
  8. `<your "how I work" differentiator, e.g. "builder PM" / "PMs who code">`

- **Hard-filter facets** (carried into every query / saved-search): `<EXAMPLE: US-based, Remote or Hybrid, Mid-Senior+ seniority>`.

**Concrete WebSearch queries** (the headless run executes these against ATS hosts; ~8–10, rotate per run). Replace the example keywords; keep the `site:` pattern — it targets ATS boards directly:

1. `<"Senior Product Manager" (evals OR "AI quality" OR groundedness) site:job-boards.greenhouse.io>`
2. `<"Staff Product Manager" (evals OR "AI quality") site:jobs.ashbyhq.com>`
3. `<"Principal Product Manager" ("internal AI" OR "employee productivity") site:job-boards.greenhouse.io>`
4. `<"Senior Product Manager" ("AI agents" OR agentic OR "applied AI") site:jobs.ashbyhq.com>`
5. `<"Senior Product Manager" ("data products" OR "analytics platform") site:job-boards.greenhouse.io>`
6. `<("Founding Product Manager" OR "first Product Manager" OR "0 to 1") AI site:jobs.ashbyhq.com>`
7. `<"Senior Product Manager" (<your-domain-4-keywords>) site:job-boards.greenhouse.io>`
8. `<("Senior" OR "Staff" OR "Principal") "Product Manager" (<your-domain-keywords>) remote>`
9. `<"Group Product Manager" (<your-top-keywords>) site:job-boards.greenhouse.io>`
10. `<("Senior" OR "Principal") "Product Manager" <your-top-keyword> site:jobs.ashbyhq.com>`

**LinkedIn saved-search alignment (interactive setup, feeds the headless email backbone):** configure the same title × keyword combinations as LinkedIn saved-searches (faceted: past-week, Mid-Senior/Director/Exec, Remote+Hybrid, US — e.g. `f_TPR=r604800&f_E=4,5,6&f_WT=2,3&geoId=103644278`). Those saved-searches email daily digests that the headless source step harvests — this is how role-first discovery runs without a browser. When this query set changes, re-tune the saved-searches.

---

## Headless source registry (what the nightly run may use)

**Role-first (cross-company) — the backbone:**

| Source | How | Notes |
|---|---|---|
| **Gmail job-alert digests** | Gmail MCP | **Primary backbone (~80% coverage).** LinkedIn saved-search alerts + aggregator newsletters. Company-agnostic; driven by the saved-search query set above. |
| **WebSearch on the query set** | `WebSearch` tool, queries above | Surfaces specific ATS JD URLs. **Route every hit through an ATS JSON API (below) for liveness + extraction — never score off the rendered HTML page.** |
| **HN "Who's Hiring"** | `hn.algolia.com/api/v1/search?tags=comment,story_{id}` (JSON) | Monthly thread, startup-heavy, role-first, no browser. |
| **Adzuna** (optional) | `api.adzuna.com/v1/api/jobs/...` (free key) | Cross-company aggregator REST API. |

**ATS JSON APIs — liveness + clean JD extraction:**

A scraped HTML job page can render thin-but-not-error for a *dead* role. The JSON API 404s when dead and returns the full JD when live. Resolve every candidate URL to its API:

| ATS | JSON endpoint |
|---|---|
| Greenhouse | `boards-api.greenhouse.io/v1/boards/{token}/jobs` (+ `/{id}`) |
| Ashby | `api.ashbyhq.com/posting-api/job-board/{org}` |
| Lever | `api.lever.co/v0/postings/{co}?mode=json` (+ `/{id}`) |
| SmartRecruiters | `api.smartrecruiters.com/v1/companies/{co}/postings` |
| Workable | `apply.workable.com/api/v1/widget/accounts/{id}` |
| Workday | `{tenant}.wd{N}.myworkdayjobs.com/wday/cxs/{tenant}/{site}/jobs` (POST) |

These are **company-first** — used to sweep the high-conviction list below, and to liveness-verify/extract any role surfaced role-first by WebSearch.

**Not headless (interactive pull only):** LinkedIn Saved-Jobs scrape, save write-back, DM mining, profile-viewer mining, contact mapping. The nightly run flags these as TODOs; it never attempts them.

### URL hygiene — store the ATS link, never the LinkedIn URL

A LinkedIn job URL **cannot be liveness-checked headlessly** (login/SPA), so a queue row stored as a LinkedIn URL rots silently. **Rule:** when the interactive pull surfaces a role, resolve it to its underlying ATS posting and store **that** URL (greenhouse/ashby/lever/workable/smartrecruiters/Workday-cxs) in `queue.md` — the LinkedIn "Apply" button almost always points off-LinkedIn to the company ATS. LinkedIn is a **discovery hint only**; a role earns a Tier + a queue row only once resolved to a liveness-verifiable ATS link.

---

## Optional high-conviction company list (SECONDARY — sweep directly via ATS JSON/WebFetch)

Explicitly *not* the backbone. Companies you've re-saved repeatedly — worth a direct board check each run, but the role-query set above is primary and finds the *right roles regardless of company*.

`<EXAMPLE: Company A, Company B, Company C — list 5–15 max>`

(Maintenance: the learning loop may add a company here after ≥2 saves/conversions; never let this list grow past ~15 — prune the least-recently-relevant.)

---

## Proposed queries (pending approval)

The weekly **reflect** step writes net-new query proposals here — based on what's thin in the queue, what converted recently, and adjacent themes not yet searched. **These do NOT run until you promote them** into the live query set above. This block is the one genuinely model-driven-discovery surface; everything in it is a proposal, not an action.

_(none yet — populated by the first weekly reflect run)_

Format when populated:
```
- {YYYY-MM-DD} PROPOSED: `{query string}` — rationale: {queue gap / recent conversion / adjacent theme}. Source signal: {what triggered it}.
```
