# PRD — agentic-job-search

> The product spec. SSOT for scope, the tracking model, the acceptance checklist, and what we deliberately do **not** build. Owned by the `pm` agent. *How* we build it: [`.claude/README.md`](../.claude/README.md).

## 1. The problem

A senior job search is a second full-time job, and every stage leaks effort:

- **Discovery is noise** — roles scattered across LinkedIn, ATS boards, alerts, referrals; most are wrong (level, discipline, location).
- **Prioritization is gut-feel** — 30 open tabs, no honest answer to "which 3 do I pursue today?" *Exciting* gets confused with *winnable*.
- **Tailoring is slow and blends in** — a real tailored resume is ~an hour, so corners get cut and materials vanish into the ATS.
- **Warm paths go unused** — the referral that 5×'s your odds needs tedious per-company mapping, so people cold-apply instead.
- **Threads go cold** — a recruiter emails, you mean to reply, it dies.
- **Prep is reinvented** every interview; there's **no feedback loop**, so effort and outcome feel disconnected.

**The thesis:** treat the search as a *learnable system, run from your own evidence, with a quality bar that won't let mediocre materials out the door.*

## 2. The product: one loop

`discover → rank → tailor → track → prep → iterate` — where **iterate feeds back** into the evidence bank that powers discover/rank/tailor. A flywheel, not a line.

| Stage | What it does | Surface |
|---|---|---|
| discover | Find roles (Gmail job-alert digests, WebSearch, ATS); drop hard-filter fails | `/job-search-discover`, `/job-search-pull` |
| rank | Score survivors: *can-win* (tier) × *want* (0–100) against `priorities.md` | (in discover/draft) |
| tailor | Resume + cover + contacts + outreach per role, behind the **Judge** gate | `/job-search-draft` |
| track | Record applications + advance status; keep warm threads alive | `/job-search-track` |
| prep | Per-round prep docs + practice vs. blind AI interviewers | `/job-search-prep`, `/mock-interview` |
| iterate | Capture what surfaced in any interview → write it back into the bank; turn gaps across your target roles into a prioritized learning plan | `interview-capture`, `/job-search-debrief`, `/job-search-upskill` |

### Launch announcement (north star — benefit-first)
> **Stop sending resumes into the void.** [Product] turns your job search into a system that finds the right roles, ranks them by what you can actually win, and writes materials good enough to stand out — all from evidence that builds itself as you go. It discovers roles and drops the wrong ones, ranks the rest by *can-I-win × do-I-want-it*, tailors a resume/cover/outreach behind a quality gate that blocks anything generic, tracks every application, preps you per round against blind AI interviewers, and iterates — every practice or real interview captures what you said and writes it back into your evidence, so your bank, resume, and ranking get sharper over time. **You don't fill in everything up front: start with a 10-minute seed; the loop builds the rest.** Your career data never leaves your machine.

## 3. Design principle: progressive, Q&A-driven onboarding

The old cliff ("write 20+ bullets + positioning up front") is replaced by a **minimal seed** + a loop that backfills the bank:

- **Two on-ramps (do either or both):** (a) the **seed (~10 min)** — career skeleton, 3–5 raw wins, one positioning sentence, `priorities.md` Current focus; or (b) **`/job-search-intake`** — drop existing docs (old resumes, perf reviews, brag docs, LinkedIn export) in `work-history/source-docs/` and it extracts the real evidence (timeline, bullets, chapters, real contact facts, stories from reviews) into the bank. Intake gives the first draft real material immediately; the seed is the zero-docs minimum. Both extract-only, never fabricate.
- **First session works anyway:** discover/rank need only the seed; the first draft draws from the bank (or, on a cold bank, the seed) and the **Judge honestly flags `[NEED: …]`** rather than fabricating; `/mock-interview` lets you *talk* (low friction) and `interview-capture` writes what surfaces into chapters → stories → coverage row → resume bullets → talking-points → positioning.
- **The coverage table is the progress bar.** After ~5–8 sessions the bank is richer than anyone writes by hand — and every entry is defensible, because it came from being interviewed on it.

## 4. Tracking model (self-contained, no daemon)

Three user-driven states:

1. **DRAFTED — stays in `queue.md`.** `/job-search-draft` marks the queue row `✎ DRAFTED {date}` (+ staged-file slug). It does **not** create a tracker row or remove the queue row. *Invariant:* no materials bundle without a `✎ DRAFTED` annotation (every bundle accounted for, without polluting the tracker funnel with roles never applied to).
2. **APPLIED — moves to `applications/tracker.md`.** `/job-search-track applied "Company / Role"` creates the **9-column** row and removes the queue row.
   `Company | Role | Status | Origin | Human conv | Applied | Next step | Contact | Notes` — `Origin` = `warm`/`cold` (warm only if the contacts file had a Tier 0–3 path).
3. **ADVANCE.** `/job-search-track` moves `applied → screen → onsite → offer/rejected`, and *optionally* runs an interactive Gmail confirmation sweep (search the company domain since the applied date, propose status changes, never auto-update on ambiguous text).

Carry over the append guards: `grep -c " || "` must be `0`; no literal `|` inside any cell; exactly 9 cells / 10 pipes per row.

## 5. Non-goals (CUT — keep them out)

These were in the kitchen-sink version and are deliberately removed. A change that reintroduces one is out of scope by default:

- **Inbound mining** (recruiter/DM/profile-viewer/invitation scraping). *Exception:* the Gmail job-alert **digest parsing** folds into `discover` — that one piece stays.
- The generic **field-notes trigger** appended to every module.
- All private life-OS / infra: **`/pulse`, `weekly-rollover`, `dependency-drift-check`, `ui-judge`, the PhantomBuster spec, `SYSTEM-MAP`.**
- No server / DB / auth / hosted UI. Local plain-text files only.

## 6. Acceptance checklist (what `qa` verifies on a fresh clone)

`git clone` → `./setup.sh` → fill the **seed** →
1. `/job-search-discover` produces a ranked `queue.md` from the seed alone.
2. `/job-search-draft` on a top role renders a **Judge-passing** bundle (scorecard in the report) and marks the queue row `✎ DRAFTED`.
3. `/job-search-track applied "…"` creates a clean 9-column row (`grep -c " || "` = 0) and clears the queue row.
4. `/mock-interview` runs a **blind** interviewer; `interview-capture` then backfills the bank — **a `stories/NN-*.md` appears and a coverage row flips** (empty-bank → first-capture path).
5. The privacy auto-fail scan returns clean across all shipped files.
6. The first run reads as **productive, not broken** (gap flags = "here's what we'll build").

Ship only when (4) — the empty-bank → first-capture path — passes. That path *is* the new first-run experience.
