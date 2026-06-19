---
description: Onboarding accelerator. Ingests documents you already have — old resumes, performance reviews, brag/impact docs, a LinkedIn export — from work-history/source-docs/ and extracts them into your evidence bank (career-timeline, resume bullets, chapters, positioning, stories), so your FIRST draft has real material instead of an empty bank. Honesty-gated: extracts only what's in the docs, flags gaps as [NEED], never fabricates. Complements the 10-min seed and the mock/capture loop.
---

You are running `/job-search-intake` — the **document on-ramp** for the evidence bank. Today's date is in your system context.

This is the fast way to go from empty to a usable bank without hand-writing it or waiting for mock sessions: you drop documents you already have into `source-docs/`, and this extracts the real evidence from them. It is the document-sourced sibling of `interview-capture` (which sources from interviews) and uses the same EAGER fan-out + the same no-fabrication discipline.

## Step 0 — Load config
Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json`. If missing, tell the user to run `./setup.sh` and stop.

## Step 1 — Read the source docs
List `${WORKHISTORY_DIR}/source-docs/`. Read every document the user dropped there:
- Plain text / Markdown: read directly.
- **PDF / DOCX:** read if your tools can extract text; if not, tell the user to export/convert to `.md` or `.txt` (or paste the content) and continue with what you can read. Don't guess at unreadable content.
- Typical inputs: previous resumes (any version), performance/calibration reviews, promotion packets, brag/impact docs, a LinkedIn profile export, project retros.

If `source-docs/` is empty: stop and tell the user *"Drop your existing resumes / performance reviews / brag docs into `${WORKHISTORY_DIR}/source-docs/` and re-run — or skip intake and build the bank via `/mock-interview`."*

## Step 2 — Extract, classify, and propagate (behind ONE confirmed diff)

Go through the docs and pull out **only what is actually stated** (this is an extraction, not a generation). Run the EAGER fan-out — present the whole set of proposed writes as a single reviewable diff, write only after the user confirms:

0. **First-real-capture cleanup (fresh bank only).** Same rule as `interview-capture`: if the bank is still all-scaffolded examples (`stories/` holds only `01-example-story.md` AND the coverage table is all-`<EXAMPLE>`/placeholder), delete `01-example-story.md`, delete the scaffolded `2024-example-chapter.md`, clear the example coverage rows (keep header + legend), and start real stories at `01`. If the bank already has real content, skip — never touch real rows.
1. **`career-timeline.md`** — every role with company + title + **dates exactly as written in the docs** (don't round or invent). Keep the timeline contiguous; if a doc leaves a gap, mark `[NEED YOUR INPUT: dates for <gap>]`.
2. **`resume-master.md`** — for each accomplishment found, add a tagged, ATS-clean bullet **verbatim-faithful to the doc** (lead with impact; keep the doc's real numbers; gloss internal product names). Capture the **contact block facts that ARE in the docs** — name, city, email — into the resume-master contact block so later drafts use the real ones (this is what stops a drafter inventing a city/tenure on a thin bank).
3. **`chapters/YYYY-*.md`** — group accomplishments by role/era into chapter files with the extended context the docs provide.
4. **`synthesis/positioning.md`** — if the docs make a domain or trait clear (repeated across docs), draft the matching positioning statement; otherwise leave the scaffold + a `[NEED]`.
5. **`stories/NN-*.md` + coverage row** — if a doc narrates a behavioral episode (a perf review often does), draft a STAR story + add its coverage row (status `🟡 draft` until you can tell it cold; **never** mark `✅` from a document alone, and never flip `✅→❌`).
6. **`synthesis/peer-quotes.md`** — capture verbatim peer/manager quotes from reviews (reference/interview use only; never rendered into resume/cover).

## Step 3 — Honesty rules (the same bar the Judge enforces)
- **Extract, never invent.** Every fact must trace to a specific doc. No invented metrics, dates, locations, titles, or employers.
- **Conflation guard:** don't merge distinct tenures into one claim (e.g. total years vs. domain-specific years) — keep them separate, as the docs state them.
- **Flag, don't fill:** anything the docs imply but don't state → `[NEED YOUR INPUT: …]`, not a guess.
- **Provenance note:** in each chapter, add an HTML comment `<!-- intake {today}: from source-docs/<file> -->` so later steps know it came from a document, not a live telling.

## Step 4 — Report
```
✓ Intake complete — {N} docs read
Bank built: career-timeline ({R} roles), resume-master (+{B} bullets), chapters (+{C}), stories (+{S}, all 🟡 draft), positioning ({updated/scaffold}), peer-quotes (+{Q})
Contact facts captured: name / city / email {from which doc}
[NEED YOUR INPUT] gaps: {list}
Next: run /job-search-discover, then /job-search-draft (now backed by real evidence). Sharpen stories cold via /mock-interview.
```

## Edge cases
- **A doc contradicts another** (e.g. two resumes with different dates): surface both, ask which is current; don't silently pick.
- **Only a resume, no reviews:** fine — you still get timeline + bullets + contact facts (the cold-start essentials). Stories stay thin until `/mock-interview`.
- **Scanned/image PDF (no text layer):** tell the user it isn't machine-readable; ask for a text export.
- **Re-run after adding more docs:** treat already-captured facts as existing content (don't duplicate; never `✅→❌`); only add net-new.
