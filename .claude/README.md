# How this repo is built (`.claude/` dev workflow)

This folder holds the **product** (`commands/`, `skill-modules/`, the interviewer `agents/`) *and* the **dev-agent team** that builds it. This file is for contributors — it documents how we work, not how the product runs. (End users never need it; the product surface is the `/job-search-*` and `/mock-interview` commands.)

> SSOT for *what* we're building: [`docs/PRD.md`](../docs/PRD.md). This file is *how*.

## The team (role agents in `agents/`)

| Agent | Owns |
|---|---|
| `pm` | Scope + the bar: the PRD, what ships, whether a stranger can succeed. Keeper of the CUT list. |
| `engineering` | Implementation: parameterize paths into `config.json`, keep orchestration logic intact, write the modules/commands/templates. |
| `docs` | The 30-min onboarding path: QUICKSTART, CUSTOMIZATION, PRIVACY, ARCHITECTURE. |
| `qa` | Verifies the loop end-to-end **on a fresh clone** against the PRD acceptance checklist. Suspicious by design; can't merge. |
| `privacy` | The leak gate: nothing personal to the author ships. Runs last, before any push. |

The four interviewer agents (`ai-pm-interviewer`, `behavioral-pm-interviewer`, `product-sense-pm-interviewer`, `product-analytics-pm-interviewer`) are **product**, not dev-team — they run inside `/mock-interview`.

*Not on this team, by design:* no `designer` (no UI), no separate `security` (the only real risk is personal-data leakage — `privacy` owns it), no domain `therapist`. Adding them would be cargo-culting a UI/clinical team onto a markdown skill repo.

## The pipeline (gates, borrowed from a Plan→Build→Review→Test→Ship flow)

Work moves through gates; each names the owning agent. It's a sequence, not parallel specialties — this is a single-surface markdown repo.

1. **Plan** (`pm` + `engineering`) — scope the change against the PRD; confirm it doesn't reintroduce a CUT item; weigh the approach against the invariants below.
2. **Build** (`engineering`) — implement. Parameterize, don't hardcode. Preserve orchestration logic; generalize by extraction.
3. **Review** (`engineering`) — re-read the diff for correctness + the invariants.
4. **QA** (`qa`) — fresh-clone, empty-bank end-to-end run against the acceptance checklist. Files issues.
5. **Privacy** (`privacy`) — auto-fail scan across all shipped files. Blocks until clean.
6. **Ship** (`pm`) — commit on a branch; the human merges.

## Invariants (load-bearing — every change preserves these)

1. **The loop is the product.** `discover → rank → tailor → track → prep → iterate`. Don't add a stage; don't ship a feature that isn't one of these.
2. **The Judge is un-skippable.** Every resume passes `resume-judge.md`; its scorecard appears in the draft report.
3. **Interviewers stay blind.** The four interviewer agents never read prep/evidence files; only `interview-capture` writes them. Breaking this breaks the whole design.
4. **Tracking has no premature rows.** Draft marks the queue row `✎ DRAFTED`; the tracker row appears only on `applied`. No `||` row-fusion.
5. **Progressive onboarding.** The loop builds the evidence bank; never reintroduce a "fill everything up front" step.
6. **Data stays local.** Plain-text files on the user's machine; no server, no DB, no telemetry. `config.json` + the data folders are gitignored.
7. **Nothing personal ships.** De-personalized templates only; `privacy` is the final gate.
8. **Keep the CUT list cut.** See the PRD non-goals.
