# Architecture

The system is a set of **Claude Code skill modules** (Markdown procedures in
`.claude/skill-modules/`) that orchestrate Claude against plain-text files in two folders
you own. There is no server and no database — the files *are* the state.

For scope, the tracking model, and the non-goals (what we deliberately do **not** build), the
SSOT is **[docs/PRD.md](PRD.md)**. This page is *how it's wired*.

## The loop — a six-stage flywheel

The product is one loop: **discover → rank → tailor → track → prep → iterate**. It's a
flywheel, not a line, because **iterate feeds captured evidence back into the bank** that powers
discover, rank, and tailor. The more you run it, the better every earlier stage gets.

```
                         ┌──────────────────────────────────────────┐
                         │            EVIDENCE BANK                  │
                         │  ${WORKHISTORY_DIR}:                      │
                         │   chapters/ → stories/ → resume-master.md │
                         │   → positioning.md   (coverage = progress)│
                         └───▲──────────────────────────────┬───────┘
              writes back    │                              │  reads from
       (interview-capture)   │                              ▼
   ┌─────────────────────────┴───┐              ┌──────────────────────────────┐
   │ 6. ITERATE                   │              │ 1. DISCOVER                   │
   │  /mock-interview (blind AI)  │              │  /job-search-discover         │
   │  /job-search-debrief (live)  │              │   Gmail digests + web + ATS   │
   │  → interview-capture writes  │              │  /job-search-pull (LinkedIn)  │
   │    chapters→stories→bullets  │              │   → drop hard-filter fails    │
   │    →talking-points→position  │              └──────────────┬───────────────┘
   └──────────────▲──────────────┘                             ▼
                  │                              ┌──────────────────────────────┐
   ┌──────────────┴──────────────┐              │ 2. RANK                       │
   │ 5. PREP                      │              │  tier (can-win) × want (0–100)│
   │  /job-search-prep (per round)│              │  vs priorities.md → queue.md  │
   └──────────────▲──────────────┘              └──────────────┬───────────────┘
                  │                                             ▼
   ┌──────────────┴──────────────┐              ┌──────────────────────────────┐
   │ 4. TRACK                     │   applied    │ 3. TAILOR                     │
   │  /job-search-track           │◀─────────────┤  /job-search-draft            │
   │   applied→screen→onsite→     │              │   resume·cover·contacts·      │
   │   offer/rejected             │              │   outreach, behind the Judge  │
   │  9-col applications/tracker.md│              │   marks queue row ✎ DRAFTED   │
   └──────────────────────────────┘              └──────────────────────────────┘
```

`priorities.md` judges; `discovery.md` finds. You own `priorities.md`'s `## Current focus`; the
agent maintains `## Observed patterns` / `## Anti-patterns` from your save/skip signals.

## Progressive onboarding: the seed builds the bank

You don't fill the whole evidence bank up front. You write a **10-minute seed**
(`${WORKHISTORY_DIR}/seed.md`): career skeleton, 3–5 raw wins, one positioning sentence, plus
`priorities.md`'s `## Current focus`. Everything else starts structured-but-empty.

The loop backfills the rest:

- **Discover/rank** need only the seed.
- **The first draft is intentionally rough** — with a thin bank the Judge won't fabricate; it
  flags `[NEED: …]` gaps honestly.
- **`/mock-interview` and `/job-search-debrief`** are how the bank grows. Both run
  `interview-capture`, which writes what surfaced through the chain:
  `chapters/ → stories/ → stories/README.md coverage row → resume-master.md → talking-points → positioning.md`.
- **The coverage table in `stories/README.md` is the progress bar.** A competency with no
  `✅ deployable` story is a visible gap; capture flips rows as you go (never `✅ → ❌`).

After ~5–8 sessions the bank is richer than anyone writes by hand — and every entry is
defensible, because it came from being interviewed on it.

## The two folders

| Folder | Variable | Role |
|---|---|---|
| Job-search state | `${JOBSEARCH_DIR}` | queue, tracker, drafts, priorities, discovery, interview-prep — read/write |
| Career evidence | `${WORKHISTORY_DIR}` | seed, resume bank, stories, chapters, positioning — read/write by capture, read-only to draft/prep |

Both are resolved from `config.json` (`paths.*`). `setup.sh` scaffolds them from
`templates/` so you start with example-filled, blank versions. The evidence bank is read-only to
the *draft* and *prep* stages; only `interview-capture` (run by iterate) writes to it.

## The tracking model

Three user-driven states, no daemon (full spec: [PRD §4](PRD.md)):

1. **DRAFTED — stays in `queue.md`.** `/job-search-draft` marks the queue row `✎ DRAFTED {date}`
   (+ staged-file slug). It does **not** create a tracker row and does **not** remove the queue
   row. *Invariant:* no materials bundle without a `✎ DRAFTED` annotation in the same turn.
2. **APPLIED — moves to `applications/tracker.md`.** `/job-search-track applied "Company / Role"`
   creates the **9-column** row and clears the queue row.
3. **ADVANCE.** `/job-search-track` moves `applied → screen → onsite → offer/rejected`, and can
   optionally run an interactive Gmail confirmation sweep.

There is no `drafting` tracker status — a drafted-but-not-applied role lives in the queue marked
`✎ DRAFTED`, so the tracker funnel stays clean.

## The resume sub-pipeline (the highest-leverage part of tailor)

Inside `/job-search-draft`, the resume isn't one step — it's a pipeline with an
**un-skippable quality gate**, the Judge:

```
positioning (pick a statement A–I)
  → read JD → select + write bullets (from your resume bank)
  → render (DOCX/PDF)
  → JD-match scorecard (coverage + missing-keyword gaps)
  → ★ JUDGE PASS ★  (un-skippable)
        score 6 criteria — impact · JD-match · relevance · differentiation · honesty · scan
        → rewrite only the FAILs → re-render → re-judge once (≤2 iterations)
  → cover letter → contacts + outreach → mark queue row ✎ DRAFTED
```

The Judge (`.claude/skill-modules/resume-judge.md`) is what keeps a tailored resume from
blending in. Its scorecard must appear in the per-role report. With a thin bank early on, the
Judge passes by being honest — it leaves `[NEED: …]` flags rather than inventing detail.

## Discovery: role-first, not company-first

`discovery.md` holds a query set built from *role attributes* (titles × differentiator
keywords × hard-filter facets), plus a generic ATS liveness check across Greenhouse, Ashby,
Lever, Workable, SmartRecruiters, and Workday, and — when Gmail is connected — your job-alert
digest parsing. `priorities.md` judges; `discovery.md` finds.

> A note on scope: the system mines **job-alert digests** only. Recruiter/DM/profile-viewer
> scraping is a deliberate non-goal — see [PRD §5](PRD.md).
