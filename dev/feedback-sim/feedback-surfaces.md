# Feedback surfaces (the rubric)  ·  v1 (2026-06-19)

The dimensions the `qa` agent scores at the end of a feedback-sim run. Each gets a **1–5 score** + **1–2 sentences in the customer's voice**. Keep it honest — a logged 2 the team can fix beats an inflated 4.

| # | Surface | What it measures | A 5 looks like | A 1 looks like |
|---|---|---|---|---|
| **F1** | Onboarding friction | seed → first value | Filled the seed (or dropped existing docs) and got real value with no dead end | Hit a blank/broken step before any value |
| **F2** | Discover / rank relevance | did the queue make sense for this customer | Top rows are genuinely winnable + wanted; junk filtered; ranks feel honest | Irrelevant or mis-tiered roles; bad filters |
| **F3** | Tailor quality + Judge honesty | is the resume sendable + did the Judge block fabrication | Tailored, differentiated, **every claim traces to evidence**; gaps flagged `[NEED]` | Generic, OR fabricated facts (location/tenure/dates) slipped past the Judge |
| **F4** | Loop-handoff integrity | the plumbing across stages | `✎ DRAFTED` → clean 9-col tracker; no `||`; queue clears | Broken/duplicated rows; lost state |
| **F5** | Interview-capture fidelity | did *talking* grow the bank | A real story/coverage flip/resume bullet appeared from spoken answers; no `✅→❌` | Nothing propagated, or examples left as residue |
| **F6** | Would they keep using it | overall pull | "Yes — the value is obvious" | "No — too much friction / can't trust the output" |

## Scoring guidance
- Score against the **PRD acceptance checklist** (`docs/PRD.md` §6) + the invariants (`.claude/README.md`) for the correctness half (F3/F4/F5), and against the customer's lived experience for the felt half (F1/F2/F6).
- **F3 and F5 are the highest-signal.** F5 is the product's core promise (the flywheel). F3 is the trust gate — a high F5 with a low F3 means "great evidence, unsendable output."
- Always file concrete **issues** (title / severity / fix direction) alongside the scores; the scores trend over runs, the issues are the work.

## Changelog
| Version | Date | Change |
|---|---|---|
| v1 | 2026-06-19 | Initial surfaces F1–F6, defined from the first John-AI-PM run. |
