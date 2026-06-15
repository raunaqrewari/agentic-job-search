# Architecture

The system is a set of **Claude Code skill modules** (Markdown procedures in
`.claude/skill-modules/`) that orchestrate Claude against plain-text files in two folders
you own. There is no server and no database — the files *are* the state.

## The loop

```
                ┌──────────────────────────────────────────────────────┐
                │  LinkedIn (your logged-in Chrome) ← bidirectional     │
                └────────────────────────┬─────────────────────────────┘
                                          │
   ┌──────────────────────────────────────┴───────────────────────────┐
   │  /job-search-pull   (interactive, 2–3×/week)                       │
   │   1. Read your Saved Jobs                                          │
   │   2. Diff vs the prior pull → learning signals                     │
   │   3. Search LinkedIn against priorities.md                         │
   │   4. Save top picks back to LinkedIn (you confirm first, ≤5)       │
   │   5. Map mutual connections per company                            │
   │   6. Update priorities.md from the signals                         │
   └────────────┬─────────────────────────┬────────────────────────────┘
                │                          │
                ▼                          ▼
        queue.md (ranked)          priorities.md (evolves)
                │                          ▲
                ▼                          │  you edit "Current focus";
   ┌─────────────────────────────────────┐│  agent maintains "Observed patterns"
   │  /job-search-draft (top 5 default)  ││
   │   per role, 4 artifacts:            ││
   │   1. resume/<slug>.md               ││
   │   2. cover-letters/<slug>.md        ││
   │   3. networking/contacts-<slug>.md  ││
   │   4. networking/outreach-<slug>.md  ││
   │   + tracker row (same turn)         ││
   └────────────────┬────────────────────┘│
                    ▼                      │
       applications/tracker.md ────────────┘
            │ status: drafting → applied → screen → onsite → offer
            ▼
   ┌─────────────────────────────────────┐
   │  /job-search-prep  (per round)      │
   └─────────────────────────────────────┘
            │
            ▼
   morning brief (headless, daily) — flags stale rows, undrafted queue,
   unprepped interviews, and surfaces the learning notes
```

## The two folders

| Folder | Variable | Role |
|---|---|---|
| Job-search state | `${JOBSEARCH_DIR}` | queue, tracker, drafts, priorities, discovery — read/write |
| Career evidence | `${WORKHISTORY_DIR}` | resume bullet bank + positioning — **read-only** source for drafts |

Both are resolved from `config.json` (`paths.*`). `setup.sh` scaffolds them from
`templates/` so you start with example-filled, blank versions.

## The resume sub-pipeline (the highest-leverage part)

Inside `/job-search-draft`, the resume isn't one step — it's a pipeline with an
**un-skippable quality gate**, the Judge:

```
positioning (pick a statement A–H)
  → read JD → select + write bullets (from your resume bank)
  → render (DOCX/PDF)
  → JD-match scorecard (coverage + missing-keyword gaps)
  → ★ JUDGE PASS ★  (un-skippable)
        score 6 criteria — impact · JD-match · relevance · differentiation · honesty · scan
        → rewrite only the FAILs → re-render → re-judge once (≤2 iterations)
  → cover letter → contacts + outreach → tracker row
```

The Judge (`.claude/skill-modules/resume-judge.md`) is what keeps a tailored resume from
blending in. Its scorecard must appear in the per-role report.

## The learning loop

`/job-search-pull` updates `priorities.md` from three signals:
1. **You manually saved a role on LinkedIn** → strong positive.
2. **You un-saved a role the agent had saved** → strong negative.
3. **Your prose feedback** (in `priorities.md` or chat) → highest weight.

The agent maintains `## Observed patterns` and `## Anti-patterns`; **you** own
`## Current focus`. Every change is logged in `## Feedback log` for audit.

## Discovery: role-first, not company-first

`discovery.md` holds a query set built from *role attributes* (titles × differentiator
keywords × hard-filter facets), plus a generic ATS liveness check across Greenhouse, Ashby,
Lever, Workable, SmartRecruiters, and Workday. `priorities.md` judges; `discovery.md` finds.
