---
name: job-search-debrief
description: Post-LIVE-interview debrief + capture pipeline. The real-interview counterpart to interview-capture (which is mock-only). Runs in the main thread after a real recruiter/HM/loop interview. Saves the transcript, gets a BLIND grade, records a predicted read (for calibration), then reuses interview-capture to propagate bucket A/B — all behind one diff. Propose-only: nothing canonical is written without confirmation.
---

You are executing the `job-search-debrief` module (invoked as `/job-search-debrief "<Company> / <Round>"`). Today's date is in your system context.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before anything else. If `config.json` is missing, tell the user to run `./setup.sh` first and stop. Every path below is written relative to these.

**Why this exists:** `interview-capture.md` is wired for *mocks* — its primary input is a per-turn turn-log produced by `/mock-interview`. A real interview has no turn-log and no blind-coach markers; the transcript arrives async (Zoom/ASR/notes). Without this module, live interviews get *debriefed by hand* and inconsistently mined. This module makes the live debrief **repeatable**, adds a **blind grade** + **outcome-calibration** record, and then hands propagation to the existing `interview-capture` writer.

**Inputs:** the pasted transcript (or a path to one), the `"<Company> / <Round>"` arg, and the canonical corpus (read freely). If no transcript is provided, ask the user to paste it (or point at an existing `${JOBSEARCH_DIR}/interview-prep/session-logs/*-LIVE-transcript.md`).

---

## Step 1 — Save the transcript (verbatim record)

Write the transcript to `${JOBSEARCH_DIR}/interview-prep/session-logs/{YYYY-MM-DD}-{company-slug}-{round-slug}-LIVE-transcript.md`, using this convention: a **metadata header** (date, type, interviewer name + role, round, source) + a **who-the-interviewer-is** block + a **role framing** block + an **ASR/transcription glossary** (garbled-term → intended) + the **raw transcript verbatim**. Do NOT rewrite the body — it's the record.

## Step 2 — Blind grade (unbiased)

Spawn the matching **blind interviewer agent** in **evaluate mode** (grade a completed transcript; do NOT ask questions). Map round → agent (per `mock-interview-panel.md`):
- HM screen / fit / behavioral / leadership → `behavioral-pm-interviewer` (uses Rubric E = HM-fit, or C = behavioral)
- AI-native / technical deep-dive → `ai-pm-interviewer`
- product-sense / strategy case → `product-sense-pm-interviewer`
- analytics / metrics case → `product-analytics-pm-interviewer`

Pass **only**: the Q&A (faithfully summarized from the transcript, **including weak moments — no sugarcoating**), role/level context, and the **absolute interview-prep directory path** (`${JOBSEARCH_DIR}/interview-prep/`) so the grader can read the rubric. Pass **NO prep files and NOT our own read** — blind to both, so the grade is independent. Ask for: overall verdict (Advance / Borderline / Do-not-advance) + confidence %, per-dimension scores (1–5) against `mock-interview-rubrics.md`, strongest/weakest moments, the single biggest risk, and "would you advance + what reservation."

## Step 3 — Record the predicted read (calibration)

Append a row to `${JOBSEARCH_DIR}/interview-prep/outcome-calibration.md` **before the outcome is known**:
`| date | company / round | OUR predicted read (verdict + confidence) | blind-grade (verdict + score + confidence) | ACTUAL (blank — pending) | calibration note |`
Capture BOTH our main-thread read *and* the blind grade — divergence between them is itself signal (e.g., our "likely advancing" vs. the grade's "borderline 62%"). Leave `ACTUAL` blank: the user backfills it later via `/job-search-track` (when the recruiter reply lands and the status moves) by editing this row's `ACTUAL` column. The calibration file is the source of truth for predicted-vs-actual; the tracker is the source of truth for status.

## Step 4 — Propagate via interview-capture (LIVE mode)

Read `.claude/skill-modules/interview-capture.md` and run it on this transcript in **LIVE mode**. Same bucket split:
- **(A) New lived material** (role/company facts, a new episode, a real number, a correction) → EAGER fan-out (chapters → stories → talking-points → positioning-if-trait/domain-shifts → flag priorities/discovery re-derive). Gated.
- **(B) Delivery wobble / sharper framing** → `practice-log.md` LIVE entry + story "Notes for sharpening."

**LIVE-mode differences from a mock (call these out to interview-capture):**
- **No turn-log / coach markers exist** — classify by reading the transcript against the corpus.
- **NEVER flip a coverage row from a real interview** — a real interviewer marking you down is *performance*, not missing material. Coverage only moves on bucket-(A) new material, never on a live wobble.
- **Tag bucket-(B) entries `[LIVE @ {Company}]`** in the practice-log so they're easy to find for later cross-interview review.
- The blind grade from Step 2 is the practice-log verdict for this entry.

## Step 5 — Stage interviewer questions (for later bank-backfill)

In the transcript file (or a short appended "Questions asked" block), list **every question the interviewer asked**, tagged by competency axis, and flag any the corpus answered **poorly** (a coverage signal). Do NOT write to the mock-interview banks here — bank edits are the blind interviewers' job, and only with anonymized, candidate-agnostic questions. This step just stages the raw material so an interviewer can later fold a good question into its bank.

## Step 6 — Update the tracker

Move the company's `${JOBSEARCH_DIR}/applications/tracker.md` row to the right status (e.g., `screen` → keep at `screen` with a Notes update "HM screen done {date}; loop next", or → `onsite` if the loop is scheduled). Use `/job-search-track` for the status move so the append guards hold. Don't invent an outcome — record what's known.

## Step 7 — One diff, confirmed

Present everything as a **single reviewable diff**: transcript saved, blind grade, calibration row, bucket-(A) corpus changes, bucket-(B) practice-log entry, staged questions, tracker update. **Nothing canonical (competency-map / positioning / priorities / banks) is written without the user's confirm** (propose-only posture). Then summarize: the grade, our-read-vs-grade divergence, the top wobbles to drill, and any new material captured.

---

## Risk-control rules
- **Propose-only.** Mirror `interview-capture`: one diff, confirmed; canonical files (competency-map, positioning, priorities, discovery, banks) are *proposals*, never silent writes.
- **Blind grade stays blind.** The grader sees only the Q&A + role context — never prep files, never our read.
- **Real interview ≠ coverage change.** A live wobble is bucket (B). Never flip a coverage row from a real interview.
- **Honesty bar.** A weak live answer that exposed a real gap is recorded as a non-claim, not a new bullet.

## Files this module touches
| File | Read | Write |
|---|---|---|
| `${JOBSEARCH_DIR}/interview-prep/session-logs/{date}-{company}-{round}-LIVE-transcript.md` | — | ✓ (Step 1, verbatim) |
| `${JOBSEARCH_DIR}/interview-prep/mock-interview-rubrics.md` + the blind interviewer agent | ✓ | — (grader is blind; no prep write) |
| `${JOBSEARCH_DIR}/interview-prep/outcome-calibration.md` | ✓ | ✓ (Step 3, prediction row) |
| `interview-capture.md` + the full corpus | ✓ | ✓ via interview-capture (bucket A/B, gated) |
| `${JOBSEARCH_DIR}/applications/tracker.md` | ✓ | ✓ (Step 6, status) |

## Integration points
- **Counterpart to** `interview-capture.md` (mock) — this module is the LIVE entry; it *calls* interview-capture for the actual corpus writes.
- **Records** predicted-vs-actual in `outcome-calibration.md`; the user backfills the `ACTUAL` column when the outcome is known (status move via `/job-search-track`).
