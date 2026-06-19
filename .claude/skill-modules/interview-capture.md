---
name: interview-capture
description: Post-mock-interview capture + propagation. Runs in the main thread (the orchestrator), NOT inside a blind interviewer. Reads a finished mock-interview session, splits what surfaced into (A) new lived material → EAGER-propagate through the corpus, and (B) delivery wobbles → practice-log + story sharpening notes. Candidate-aware (the opposite of the interviewers). Never flips a coverage row ✅→❌; presents one diff for review.
---

You are executing the `interview-capture` module. Today's date is in your system context.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before anything else. Every path below is written relative to these.

## What this module is

This module is the bridge that lets a **blind** mock-interview panel still improve the candidate's canonical files. The panel interviewers (`ai-pm-interviewer`, `behavioral-pm-interviewer`, `product-sense-pm-interviewer`, `product-analytics-pm-interviewer`) are forbidden from reading or writing prep files — that's what keeps their questions unbiased. So **nothing they surface gets written by them.** This module, run by the orchestrator (main-thread Claude) after a session, does all the writing.

It is **candidate-aware**: unlike the interviewers, it reads the full prep corpus, because its job is precisely to diff what the candidate said against what's already captured and propagate the delta.

## When it runs

| Trigger | How | Mode |
|---|---|---|
| **After any panel mock** | `read this module and run it on the session above` | Interactive; present one diff |
| **After a LIVE interview** | called by `.claude/skill-modules/job-search-debrief.md` (`/job-search-debrief`) | Interactive; **LIVE mode** (see below) |
| **Manual catch-up** | Point it at a `practice-log.md` entry or a pasted transcript | Interactive |

**LIVE mode (real interview, not a mock) — three differences:**
1. **No turn-log / coach markers exist** — the input is a raw `session-logs/*-LIVE-transcript.md`. Classify bucket (A)/(B) by reading the transcript against the corpus yourself (slower, more judgment).
2. **NEVER flip a coverage row from a real interview.** A real interviewer marking the candidate down is *performance*, not missing material — that's bucket (B). Coverage only moves on genuinely new bucket-(A) material.
3. **Tag bucket-(B) practice-log entries `[LIVE @ {Company}]`** so they're easy to find later for cross-interview review. Use the blind grade from `job-search-debrief` Step 2 as the entry's verdict.

## Inputs

- The **turn-log** (primary, when present): `${JOBSEARCH_DIR}/interview-prep/session-logs/{date}-{competency}-turnlog.md`, written turn-by-turn by `/mock-interview` Step 3. It already separates, per turn, 🆕 new lived material / ✏️ corrections / 💎 framing wins / ⚠️ delivery wobbles with target files — so it's the richest, most durable session evidence and the **preferred input**. Read it first; it pre-sorts most of Step 1 for you (still verify against the corpus before propagating).
- The **session**: the interviewer's questions + the candidate's (validated) answers + the interviewer's closing calibration read. Usually the current chat transcript; may be a `practice-log.md` entry. Use this to fill gaps the turn-log doesn't cover.
- The **canonical corpus** (read freely): `${WORKHISTORY_DIR}/chapters/*`, `${WORKHISTORY_DIR}/stories/*` (incl. `README.md` coverage table), `${WORKHISTORY_DIR}/resume-master.md`, `${WORKHISTORY_DIR}/synthesis/positioning.md`, `${JOBSEARCH_DIR}/interview-prep/talking-points.md`, `${JOBSEARCH_DIR}/interview-prep/practice-log.md`.

## Step 1 — Read the session and classify each surfaced item

Go through the candidate's answers and the interviewer's read. Sort everything into two buckets:

- **(A) New lived material** — a real episode, number, decision, architecture detail, or stakeholder dynamic that is **not yet** captured in any `chapters/*` file. (Test: would this be new to someone who'd read the whole corpus?) Example: a conflict they narrated that no existing story covers; a real eval number; a decision rationale.
- **(B) Delivery wobble / sharper framing** — the *material* already exists in the corpus, but the candidate (i) couldn't deliver it cold, (ii) wobbled on a specific probe, or (iii) a better structure/line emerged during the session. This is about *performance*, not coverage.

If an item is ambiguous, default to (B) — only treat something as (A) if you can point to the specific new fact.

## Step 2 — Bucket (A): EAGER-propagate the new material

For each (A) item, run the full EAGER fan-out **behind ONE confirmed diff** — present the whole chain below as a single reviewable change, then write only after the user confirms. The chain, in order:

0. **First-real-capture cleanup (fresh bank only).** Before writing, check whether the bank is still all-scaffolded examples: `${WORKHISTORY_DIR}/stories/` holds only `01-example-story.md` AND the `stories/README.md` coverage table is all-`<EXAMPLE>`/placeholder rows. If so, this is the user's first real capture — **include in the same diff**: delete `01-example-story.md`, clear the example coverage rows (leave the table header + legend), and start the user's real story at `01` (not `02`). This keeps the coverage table an honest progress bar from row one instead of mixing real material with fictional residue. (If the bank already has real content, skip this — never touch the user's real rows.)
1. **Enrich the chapter** — add the new detail to the right `${WORKHISTORY_DIR}/chapters/YYYY-*.md`, marking any still-missing specifics as `[NEED YOUR INPUT: ...]`. (On a fresh bank, the scaffolded `2024-example-chapter.md` is likewise example residue — replace it with the real chapter rather than appending to it.)
2. **Story** — create/extend the relevant `${WORKHISTORY_DIR}/stories/NN-*.md` using the gold-standard header convention; if it's a brand-new story, take the next NN (the next free number after cleanup — `01` on a freshly-cleared bank).
3. **Flip the coverage row** — in `${WORKHISTORY_DIR}/stories/README.md`, mark the served competency row(s) and link the file. **Never flip `✅ → ❌`.** Pattern-match conservatively; partial coverage stays partial.
4. **Resume bullet(s)** — add ATS-clean tagged bullet(s) to `${WORKHISTORY_DIR}/resume-master.md`.
5. **Talking-points line** — backfill the ~20s line in `${JOBSEARCH_DIR}/interview-prep/talking-points.md`.
6. **Positioning** — update `${WORKHISTORY_DIR}/synthesis/positioning.md` **only if** a trait/domain materially shifts; if so, flag the `${JOBSEARCH_DIR}/priorities.md` re-tier rather than editing priorities directly.
7. **Sourcing re-derive (when a domain or differentiator shifts)** — a sharpened differentiator (e.g. a new eval/AI-quality story) or a new demonstrated domain must reach *what the search goes looking for*, not just the resume bank. When point 6 fired on a domain/differentiator change, also flag (in the same diff, for review): (a) re-derive `${JOBSEARCH_DIR}/priorities.md` demonstrated-domains from the updated `positioning.md`; (b) re-derive the `${JOBSEARCH_DIR}/discovery.md` differentiator-keyword set so new queries get added. Don't silently edit `priorities.md`/`discovery.md` — surface the proposed re-derivation as part of the one diff. This closes mock-interview → positioning → priorities → discovery → queue.

## Step 3 — Bucket (B): log the wobble, don't touch coverage

For each (B) item:

1. **Append a `practice-log.md` session entry** — use the per-session template; score against the matching **round-type rubric** in `${JOBSEARCH_DIR}/interview-prep/mock-interview-rubrics.md` (A product-sense / B analytics / C behavioral / D vibe-coding / E HM-fit). Record at minimum the **overall `X.X/5` + Hire / No-Hire / Additional-Round verdict**, the per-phase scores, the wobble in "Observations," and the fix in "What to fix next session." If the interviewer already emitted a structured verdict at close, carry it over verbatim rather than re-deriving.
2. **Add a sharpening note** to the relevant story's "Notes for sharpening (TBD)" section (e.g. "audio-drill the X beat"; "bank the Y number cold"). Do **not** flip its coverage row — a delivery wobble is not a coverage regression.

## Step 4 — Present one diff and confirm

Summarize: what was bucket (A) vs (B), which files each touched, and which competency rows (if any) flipped. Present as a single review-able diff. Do not silently fan out — the user confirms.

## Risk-control rules

- **This module is the ONLY writer** for interview-sourced changes. The interviewers never write prep files; if you find yourself wanting the interviewer to write, that's a signal you're in the wrong agent.
- **Never flip a coverage row `✅ → ❌`.** Coverage only goes up or holds. Delivery problems live in `practice-log.md`, not the coverage table.
- **Delivery ≠ coverage.** A wobble on existing material is bucket (B), never a coverage change.
- **Honesty bar.** Don't let a confident-sounding answer become a claim the candidate can't defend; if a probe exposed a real gap (e.g. eng owned it, not them), record it as a non-claim, not a new bullet.
- **One diff, confirmed.** Fan out eagerly across files but present it as a single reviewable change.

## Files this module touches

| File | Read | Write |
|---|---|---|
| `${JOBSEARCH_DIR}/interview-prep/session-logs/{date}-{competency}-turnlog.md` (primary input) | ✓ | — |
| The session transcript / `practice-log.md` entry | ✓ | — |
| `${WORKHISTORY_DIR}/chapters/*` | ✓ | ✓ (bucket A) |
| `${WORKHISTORY_DIR}/stories/*` (incl. `README.md` coverage table) | ✓ | ✓ (bucket A; never ✅→❌) |
| `${WORKHISTORY_DIR}/resume-master.md` | ✓ | ✓ (bucket A) |
| `${WORKHISTORY_DIR}/synthesis/positioning.md` | ✓ | ✓ (bucket A, if trait/domain shifts) |
| `${JOBSEARCH_DIR}/priorities.md` | ✓ | flag re-derive (bucket A, if domain/differentiator shifts) |
| `${JOBSEARCH_DIR}/discovery.md` (keyword set) | ✓ | flag re-derive (bucket A, if domain/differentiator shifts) |
| `${JOBSEARCH_DIR}/interview-prep/talking-points.md` | ✓ | ✓ (bucket A) |
| `${JOBSEARCH_DIR}/interview-prep/practice-log.md` | ✓ | ✓ (bucket B) |

## Integration points

- **The mock-interview panel** (`${JOBSEARCH_DIR}/interview-prep/mock-interview-panel.md`) calls this as its closing step: spawn interviewer → relay answers → **run interview-capture**.
- **The LIVE counterpart** is `job-search-debrief.md`, which calls this module in LIVE mode after a real interview.
