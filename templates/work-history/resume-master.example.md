# Resume Master — single source of truth for resume rendering

> **TEMPLATE.** Replace every `<placeholder>` and `EXAMPLE:` bullet with your own. Keep the *structure* — the contact block, summary formula, bullet-bank tagging scheme, balance ratio, and selection algorithm — those are reusable. Only the content (your bullets, skills, products) is yours to fill.

> **What this file is:** the *atoms* of your resume. Every per-role resume is a *selection* from this master, never a freshly invented bullet. The draft step reads from here.
>
> **Editing rule:** add to this file when new truth surfaces (a new bullet, skill, or tool). Don't edit it to fit one role.
>
> **ATS rule:** every bullet here is ATS-clean as written. ASCII hyphens not em-dashes. Straight quotes not curly. No arrows. Numbers as digits. Names spelled out. Per-role rendering may shorten but should never have to *clean up* characters.

---

## Contact block (constant — copy verbatim into every resume)

```
# <Your Name>

<City, State>  |  <you@email.com>  |  linkedin.com/in/<handle>
```

> Recommended: **contact line = email + LinkedIn only** (both actively monitored). Decide whether to include a phone number; if you omit it, do so consistently — never leave a `(PHONE)` placeholder on any resume or form.

### Structural invariants — every resume MUST render identically

To stop parallel-drafted resumes from drifting visually, these scaffold elements are FIXED across all roles (only the *content* is tailored):
- **Name** = `# <Your Name>` (H1). Never plain text.
- **Title band** = `**<optional "Senior"> Product Manager - {targeted role area}**` (bold line), NOT a heading.
- **Tagline** = one plain line of `Theme | Theme | Theme` directly under the title band.
- **Section headers** (`## Summary`, `## Areas of Expertise`, `## Experience`, `## Earlier Experience`, `## Education`) = `##`.
- **Most-recent role header** = `### <Title>, <Company> - <Org>  |  <start> - Present  |  <Location>`.
- Use ASCII hyphen `-` (not em-dash) and consistent ` | ` separators.

---

## Education (constant)

```
<University>
<Degree>, <Field>

<Optional second degree / university>
```

> Common render rules: **omit graduation dates and GPA** (age-bias mitigation) unless a role specifically needs them. Keep degree + field + school.

---

## Skills bank (categorized, comprehensive — subset by role)

> List everything you can credibly claim, grouped. This is the *source pool*; the rendered "Areas of Expertise" is a curated subset, not this whole list.

### Product Management
`<EXAMPLE: roadmap definition, customer discovery, product strategy, OKRs, stakeholder management, prioritization, PRD authoring, cross-functional leadership, GTM partnership, build-vs-buy analysis>`

### Data and Analytics
`<EXAMPLE: SQL, dashboarding, data modeling, instrumentation, metrics frameworks, A/B testing, experimentation, self-serve analytics>`

### AI and ML Products
`<EXAMPLE: LLM evaluation rubric design, prompt engineering, agentic workflows, RAG-adjacent grounding, model evaluation frameworks, AI safety and guardrails>`

### Programming and Tools
`<EXAMPLE: Python, SQL, Git, Claude Code, Cursor, Figma — name differentiating tools; omit commodity ones from the rendered resume>`

### Domains
`<EXAMPLE: list the product domains you've shipped in>`

---

## Bullet bank — tagged for selection

Each bullet is ATS-clean and atomic. Tags drive selection: `[chapter, competency, competency, ...]`.

**Chapter tags:** `<one per role/era, e.g. current-2025, current-2024, prev-company, internship>`.

**Competency tags:** `<EXAMPLE: analytics, ai-product, llm-evals, data-platform, 0-to-1, customer-facing, enterprise-systems, stakeholder-mgmt, strategy, execution, leadership-without-authority, ambiguity, xfn-alignment, metrics-impact, technical-roots, code-writing>`.

> Write 6–12 bullets for your most recent/most relevant role, fewer for older ones. Each bullet = an outcome with impact, in plain language. Use HTML comments `<!-- ... -->` (not blockquotes) for internal metadata the agent should see but never render.

### <Current role> — <Title>, <Company> (<years>)

EXAMPLE bullets (replace with your own real, measured outcomes):
- `[current-2025, 0-to-1, ai-product, llm-evals]` EXAMPLE: Built and shipped the team's first AI product, a `<plain-language gloss of what it does and who it helps>`; defined the 100-plus-case evaluation that set the quality bar.
- `[current-2025, 0-to-1, metrics-impact]` EXAMPLE: Launched `<product>` as the org's first in-house tool; reached 90 percent of target users within 8 weeks, covering 85 percent of the addressable population.
- `[current-2025, stakeholder-mgmt, xfn-alignment]` EXAMPLE: Drove four teams with conflicting data models to a single signed-off solution, unblocking a critical launch dependency.

### <Previous role> — <Title>, <Company> (<years>)

- `[prev-company, customer-facing, 0-to-1]` EXAMPLE: As 1 of 2 PMs in the company, owned `<surface>`; spent 18 months talking directly to customers and surfaced an unrequested use case from those calls that shipped and unlocked a new market segment.

### <Internship / earliest role> — <Title>, <Company> (<year>)

- `[internship, technical-roots, metrics-impact]` EXAMPLE: Improved `<system metric>` by 20 percent using `<method>`.

---

## Summary formula (personal pitch — apply to every per-role Summary)

The Summary is a **≤3-sentence, ~45–60-word personal pitch** (who you are / one or two signature wins WITH their impact / your #1 capability) that also doubles as the spoken "about me." Keep it lean: cut anything a recruiter will read again in Experience. It is the **narrative** half of the top third; **Areas of Expertise** is the concrete-capability half — they must do different jobs. The Summary must **NOT enumerate themes** (the tagline already states them).

**First choose the hero arc** (one of the 3 in `synthesis/positioning.md` → "The 3 hero narrative arcs"): Arc 1 end-to-end delivery in hard situations, Arc 2 serial 0-to-1 in chaos, or Arc 3 your-frontier-domain. The arc is the spine; the skeleton below fills it in. (Un-targeted / generic resume → blend Arc 3 + Arc 1.)

- **S1 — identity anchor:** `Product Manager, <N>+ years, <1-2 domains matched to the JD>`. **No level/seniority word in the body** — seniority is conveyed by scope. The only allowed "Senior" is the targeted title band at the very top.
- **S2 — signature proof WITH impact:** 1–2 **named** products, each followed by a **plain-language impact clause** (what it does / who it helps / the outcome) — name + impact, never name alone.
- **S3 — #1 capability close:** your single strongest competency, in plain language.
- **BAN in the summary:** tenure-length / team-count / re-org framing; generic optimism closes ("energized by what's newly possible"); details already carried by Experience; any invented or unmeasured metric.

## Title band + tagline (render directly under the contact block)

- **Title band:** `<optional "Senior"> Product Manager - {targeted role area}` (e.g. `Senior Product Manager - Enterprise AI & Analytics Products`). "Senior" is allowed HERE ONLY — it names the *role being targeted*, not a past level. Tailor `{targeted role area}` to the JD.
- **Tagline:** exactly **3 differentiated themes** separated by ` | ` (ATS-clean). Don't repeat what the title band says. Each theme = a capability that distinguishes you, not a generic keyword.

## Areas of Expertise (concrete capability map)

**The two top sections must do DIFFERENT jobs:**
- **Summary** = the *narrative* (prose). It does NOT enumerate themes.
- **Areas of Expertise** = the *concrete capability map* — specific methods/techniques/tools the summary doesn't name.

- **Format:** ~5 bulleted rows, each `**Capability area** - concrete methods/techniques/tools`. Use a markdown list so rows render as distinct lines.
- **Lead with your #1 capability.** Then your 3–4 next strongest, each as concrete methods (not theme words).
- **Don't feature table-stakes tools** (generic `Python`, `SQL`, `Figma`) — they dilute the section. Only name *differentiating* tooling.
- **Use language you own — no invented jargon.** Every method must trace to a real bullet/skill.

## Summary statement variants (pull from synthesis/positioning.md)

After picking the **hero arc**, pull the matching **lettered domain statement (A–I)** from `synthesis/positioning.md` for keyword/domain tailoring. The letters are the WHAT-domain layer beneath the arcs:

- **A.** Analytics / data PM — for data / analytics roles
- **B.** Your-frontier-domain PM (e.g. AI/ML) — for that domain's roles (Arc 3)
- **C.** Domain-3 PM x chaos-to-structure — for that domain's roles (Arc 1)
- **D.** Internal tools / productivity PM
- **E.** Step-change pitch — a modifier; layers onto any of A–D
- **F.** Consumer / SMB customer-facing PM
- **G.** Autonomous senior-scope IC — for sole-PM / "owns the room" roles (Arc 1)
- **H.** Serial 0-to-1 launcher — for founding-PM / first-PM roles (Arc 2)
- **I.** Multi-persona B2B SaaS PM — for enterprise SaaS / finance-tooling / reporting roles (Arc 1)

Choose the arc, pull the matching lettered statement verbatim, compress to 4–5 lines, strip any em-dashes/curly-quotes/arrows at render time.

---

## Render-time selection algorithm (for the draft step to follow)

Given a JD, the draft step should:

1. **Read the JD** and extract: required years, required skills/tools, required domain, preferred experience patterns.
2. **Pick the hero arc** (1/2/3), then the matching **lettered positioning** (A–I). Write the title band + tagline + Areas of Expertise to match.
3. **Filter the bullet bank** by tags matching the JD:
   - Always include 4–6 bullets from your most recent / highest-impact chapter.
   - Include 2–3 bullets from the chapter that best matches the JD domain.
   - Include 1–2 older bullets if relevant (these live in **Earlier Experience**).
   - **Use bullets verbatim** (they're ATS-clean); light compression / JD-keyword insertion OK, but never rewrite for new facts.
4. **Group the most-recent role's bullets** under chapter sub-headers in reverse-chron; expand the two most recent, compress older ones to 1–2 lines.
5. **Earlier Experience block:** all older roles + internships as condensed one-liners. **Timeline-contiguity guardrail:** never drop a role and leave a gap — compress, don't omit.
6. **Discovery / delivery / leadership balance:** aim for ~40% discovery (customer interviews, pilot diagnosis, problem reframing), ~40% delivery (shipped outcomes/metrics), ~20% leadership/xfn. Most banks skew delivery-heavy; if the selection has 0–1 discovery bullets, deliberately pull one in.
7. **Build the Areas of Expertise map** (~5 concrete-capability rows) from the skills-bank source pool, matched to the JD — lead with your #1 capability.
8. **Render** to the strict template (title band → summary → Areas of Expertise → Experience → Earlier Experience → Education), then run the JD-match scorecard + independent Judge pass.

> **Generic / evergreen resume (no JD):** blend Arc 3 + Arc 1 for the summary; title band `Senior Product Manager - <your evergreen role area>`; default tagline; the 5-row Areas of Expertise map; expand your two most-recent chapters, compress the rest.

---

## Notes

- **Small-N enterprise metrics — lead with penetration + outcome, not raw counts.** For products with small absolute user counts, lead with the % of the addressable population, the named business outcome, and the hours/cost saved — not raw MAU.
- **Qualitative outcomes are statable without a number; never attach an unmeasured one.** If a real effect was never quantified, state it qualitatively — do NOT invent or imply a metric. Every number must trace to something actually measured.
- **Plain-language gloss every internal/product name on first mention** — a recruiter outside your company won't know it.
- **No unexplained employment gaps — keep the timeline contiguous.** Include every employer, at least as a one-liner.
- **Update propagation:** when a new bullet is true, add it here AND keep `synthesis/positioning.md` in sync.
