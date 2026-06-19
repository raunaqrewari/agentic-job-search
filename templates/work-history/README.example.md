# Work-history corpus — data-flow contract

> **TEMPLATE.** This file is the **contract** the draft + prep steps read to know where every piece of your career evidence lives. Replace the `<placeholder>` notes with anything specific to your own folder, but **keep the file inventory and the read-only / read-write split intact** — the skill modules depend on these exact filenames and on the "system never writes here" rule.

This folder (`${WORKHISTORY_DIR}/`) is the **career-evidence corpus**: the raw atoms (bullets, skills, stories, quotes, timeline) that every per-role artifact is *selected from*, never freshly invented. The job-search side (`${JOBSEARCH_DIR}/`) consumes this folder but **never modifies it** — that one-directional rule is what keeps your source-of-truth honest.

---

## Folder layout (the inventory the modules expect)

| Path | What it is | Who writes it | Read by |
|---|---|---|---|
| `resume-master.md` | The bullet bank + skills bank + contact + education. The *atoms* of every resume. Authoring rules live here. | **You** (read-only to the system) | draft Step 2 / 3b |
| `career-timeline.md` | Chronological list of every role/company/dates. Drives timeline-contiguity + ex-coworker matching. | **You** (read-only to the system) | draft Step 2 + 3d (Tier-1 ex-coworker logic); prep Step 2 |
| `synthesis/positioning.md` | SSOT for summary / headline / cover-opener language: the 3 hero arcs + lettered statements A–I + the `## About Me` 30/60/90s pitch. | **You** (read-only to the system) | draft 3a/3b.2; prep Step 2 (pitch) |
| `synthesis/peer-quotes.md` | Pool of peer/manager/stakeholder quotes. **Reference asks + interview prep ONLY — never rendered into a resume or cover.** | **You** (read-only to the system) | draft Step 2 (item 4); prep Step 2 |
| `stories/README.md` | The canonical STORY -> COMPETENCY coverage map (table with a `deployable` status column). | **You** (read-only to the system) | prep Step 5; draft 3f (story-reuse check) |
| `stories/NN-*.md` | One STAR behavioral story per file (Situation / Task / Action / Result + competency tags). | **You** (read-only to the system) | prep Step 5 (reads the 3 best-matched) |
| `chapters/YYYY-*.md` | Per-role / per-era detail files: extended bullets + context, tagged by theme. The on-demand deep layer beneath `resume-master.md`. | **You** (read-only to the system) | draft 3a + Step 2 (item 5, read on demand); prep Step 2 |

> **Naming note:** the draft module historically referenced a `behavioral-stories/` folder; the prep module uses `stories/`. Standardize on **`stories/`** (this README's inventory) and treat `behavioral-stories/` as an alias if your modules still say it.

---

## Read-only rule (invariant the system must honor)

**The job-search side NEVER edits anything under `${WORKHISTORY_DIR}/`.** (See the draft module Contract: "Read-only on work-history.") When new truth surfaces during a search — a new metric, a needed STAR story, a sharper positioning line — the system *flags it to you* (e.g. `[NEED: a 3rd deployable AI-PM story]`) and you update the corpus by hand. This keeps the corpus a deliberate, trusted source rather than something an automated run can drift.

---

## How the steps consume this folder

**Draft (`/job-search-draft`):**
1. Reads `resume-master.md` (bullet/skills atoms) + `career-timeline.md` (contiguity + ex-coworker ties) + `synthesis/positioning.md` (which arc + lettered statement) once per session.
2. Selects bullets via the resume-master "Render-time selection algorithm" — verbatim, never rewritten for new facts.
3. For ex-coworker contact tiering (3d), cross-references `career-timeline.md` to mark a candidate as a Tier-1 direct ex-coworker.
4. Reads `chapters/YYYY-*.md` on demand only when `resume-master.md` lacks bullets for a role's competency tags.
5. **Never** pulls a `peer-quotes.md` quote into a resume or cover (authoring rule).

**Prep (`/job-search-prep`):**
1. Pulls the `## About Me` pitch from `synthesis/positioning.md` (lightly tailored, not regenerated).
2. Reads `stories/README.md` coverage table first, then the 3 best-matched `stories/NN-*.md` files for the STAR shortlist.
3. May cite `peer-quotes.md` as backing evidence in product/exec case prep — for the *spoken* answer, still never rendered into a written first-person artifact.

---

## Editing rules (for you, the corpus owner)

- Add to a file when new truth surfaces; don't bend a file to fit one role.
- Keep `career-timeline.md` contiguous — every employer, no gaps.
- When you sharpen `positioning.md`, propagate to `resume-master.md` "Summary statement variants" and to `${JOBSEARCH_DIR}/priorities.md` Layer 2.
- Keep `stories/README.md` in sync whenever you add a `stories/NN-*.md` file.
