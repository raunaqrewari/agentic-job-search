# Mock-interview panel

> **TEMPLATE.** The orchestration spec for the blind mock-interview panel. It's candidate-agnostic — keep the panel→interviewer map, the blind/capture split, and the loop verbatim. The only things to fill are the `[focus_company]`/role context the orchestrator hands each interviewer at runtime, and (optionally) your own `<artifact>` you'd show for the artifact-evidenced competencies.

The orchestration doc for the blind mock-interview panel. Each axis has its own **blind** interviewer agent, and a single non-blind **capture** module propagates whatever a session surfaces back into the canonical files.

**Design principle:** the interviewers stay *blind* (they never read the candidate's prep), so questions and probes stay unbiased. Because they're blind, they also can't write anything — so the orchestrator (main-thread Claude) runs [`interview-capture`](../../../.claude/skill-modules/interview-capture.md) after each session to do all the writing. Blindness and propagation are split on purpose.

---

## The panel

| Interviewer agent | Axis / competencies | Question bank | Status |
|---|---|---|---|
| [`ai-pm-interviewer`](../../../.claude/agents/ai-pm-interviewer.md) | **Axis 3** — AI-native craft (3.1–3.9) **+ Axis 4 technical** (4.3 API/integration, 4.4 read-code/feedback) | [`mock-interview-bank-axis3.md`](mock-interview-bank-axis3.md) (incl. Axis-4 section) | ✅ live |
| [`behavioral-pm-interviewer`](../../../.claude/agents/behavioral-pm-interviewer.md) | **Axis 2** — behavioral/leadership (2.1–2.10) + 1.5, 1.7 | [`mock-interview-bank-axis2.md`](mock-interview-bank-axis2.md) | ✅ live |
| [`product-sense-pm-interviewer`](../../../.claude/agents/product-sense-pm-interviewer.md) | **Axis 1 — product sense** (1.1 JTBD, 1.2 prioritization, 1.3 strategy/vision, 1.4 execution, 1.8 customer obsession) | [`mock-interview-bank-axis1-product-sense.md`](mock-interview-bank-axis1-product-sense.md) | ✅ live |
| [`product-analytics-pm-interviewer`](../../../.claude/agents/product-analytics-pm-interviewer.md) | **Axis 1 — analytics** (1.6 metric design + analytics cases: metric-drop debugging, experimentation/A-B, funnels, root-cause) | [`mock-interview-bank-axis1-analytics.md`](mock-interview-bank-axis1-analytics.md) | ✅ live |

### Competency → interviewer map (no gaps, no double-coverage)

- **Axis 3 (3.1–3.9):** `ai-pm-interviewer`.
- **Axis 4 technical (4.3 API/integration, 4.4 read-code/feedback):** `ai-pm-interviewer` (merged — same "technical PM who builds with AI" craft as Axis 3).
- **Axis 2 (2.1–2.10):** `behavioral-pm-interviewer`.
- **Axis 1 leadership-flavored (1.5 exec comms, 1.7 XFN leadership):** `behavioral-pm-interviewer` (they surface in the same behavioral loop).
- **Axis 1 product sense (1.1, 1.2, 1.3, 1.4, 1.8):** `product-sense-pm-interviewer`.
- **Axis 1 analytics (1.6 + analytics cases):** `product-analytics-pm-interviewer`.

### How the rest of Axis 4 is covered

**4.3 (API/integration) and 4.4 (read-code/give-feedback)** are cold-askable and live with `ai-pm-interviewer` (Axis-4 section of `mock-interview-bank-axis3.md`) — code/shipping fluency is the same craft as AI-native, so a separate technical interviewer would artificially split it. **4.2 (rapid prototyping) + 4.5 (demo-as-PRD)** now have a cold-run **live-build / vibe-coding round** (Axis-3 bank, scored on Rubric D) — the artifact is built *in the room*. **4.1 (AI-assisted coding)** stays **artifact**-evidenced — answered by *showing* `<your repo / public GitHub>` — surfacing inside "walk me through something you shipped." Deliberate, no gaps.

---

## How to run a session

**Just run `/mock-interview` (optionally with an axis/competency, e.g. `/mock-interview 3.1 3.5`).** That command (`.claude/commands/mock-interview.md`) is the executable wrapper around the loop below; this doc is its spec. The loop, for reference:

1. **Director picks** the highest-leverage competency (competency-map weight × coverage-table `State`/`Next action`), or takes the arg. States the pick + why.
2. **Spawn the matching interviewer**, passing only the role/level context. Do **not** pass any prep-file contents — the agent is blind by design.
3. **Coach drafts, then refine.** Main-thread Claude drafts the candidate's answer from real evidence (see Coach protocol below), the candidate refines it, and the *validated* answer is what goes back to the interviewer.
4. **Relay turn by turn** (see Turn mechanism below). After each answer is endorsed, **log the turn to the session turn-log** (see Turn-log below) before relaying back. The agent probes or moves on; close by asking it for a calibration read.
5. **Close with capture.** Run [`interview-capture`](../../../.claude/skill-modules/interview-capture.md), **feeding it the turn-log** as the primary session evidence: it splits what surfaced into (A) new lived material → EAGER-propagate, and (B) delivery wobbles → [`practice-log.md`](practice-log.md) + story sharpening notes; presents one diff.

### Turn-log (capture-now / write-at-close)

A per-session turn-log lives at `session-logs/{date}-{competency}-turnlog.md`, written turn-by-turn by `/mock-interview` Step 2. **Why it exists:** the richest material — corrections, new lived detail, sharper framings — surfaces in the *coach-refinement* exchange and never reaches the blind interviewer, so it would be invisible to a memory-only end-of-session capture (and lost entirely if the session is interrupted). The turn-log captures those deltas *immediately* each turn (and the director surfaces them inline), while the actual corpus writes stay **gated behind one confirmation at close** — so nothing is lost, but nothing is written prematurely (a wobble in turn 2 can resolve by turn 4). The turn-log is a transient relay, not a canonical prep file: `interview-capture` reads it; nothing propagates *out* of it except via the gated close-time diff. (Note: `session-logs/` is gitignored — see the repo `.gitignore`.)

### Coach protocol (main thread, per answer)

The drafting step is the heart of "how best to speak about my experience." For each interviewer question, the main thread:
- Drafts the strongest **honest** answer in the candidate's voice, pulled from the corpus.
- **Cites the source** (which story/chapter/talking-point the evidence came from) so it's grounded, not invented.
- **Flags overclaims** against the honesty bar (your resume-authoring rules + the "What NOT to claim" guardrails on your AI artifacts). If the question outruns the corpus, say so — a surfaced gap is the point, not something to paper over.
- Presents ✅ keep / ✏️ soften / 🔍 go deeper; refines with the candidate until endorsed.

The coach is **not** a separate agent: it shares the full-corpus info diet and is interactive with the candidate (and later runs capture) — all main-thread roles.

### Turn mechanism (operational note)

`SendMessage` is **not available** in this environment, so an interviewer subagent can't be "continued" in place. Each turn, **re-spawn the same interviewer agent fresh, passing the running transcript** (its prior questions + the candidate's validated answers) and ask for its calibration + next probe/question. The main thread holds the transcript and the interviewer's already-asked list across turns. (The interviewer re-reads its agent file + bank on each spawn — cheap, and keeps it stateless/blind.)

---

## Scoring + interview style

**Rubrics (the pass/fail).** All rounds score against one candidate-agnostic library, [`mock-interview-rubrics.md`](mock-interview-rubrics.md): Rubric A (product-sense 6-phase), B (analytics/AT 4-part), C (behavioral), D (vibe-coding), **E (hiring-manager / fit round)**. Each yields an **`X.X/5` → Hire / No-Hire / Additional-Round-Needed** verdict + a confidence band (approaching-hire / hire-moderate / hire-high-confidence). The blind interviewers *may* read this file (it's candidate-agnostic) and emit the verdict at close; `interview-capture` logs it to `practice-log.md`. Structure is generalized from a phase-weighted senior-PM grading rubric + a published Analytical-Thinking guide, anchored to **Senior+ @ `[focus_company]`**.

**HM-fit round.** The `behavioral-pm-interviewer` doubles as the hiring-manager interviewer: given a `hm` arg + the role's JD/core demands, it runs an HM-fit arc (self-presentation → role-relevant walk-through → behavioral probe → role-fit pressure → questions-back) scored on Rubric E. It stays blind to prep files but interviews against the *role context* it's handed — that context is what makes role-fit and evidence-deployment scoreable. Rubric E also scores real-interview fit-call debriefs in `practice-log.md`.

**Read-the-room.** Each interviewer adopts one of three styles per session and may switch mid-session: **silent note-taker** (silence = calibration), **collaborator** (interjects; reward visible building-on), **stress-tester** (pushes back; reward update-out-loud). How the candidate *adapts* feeds the communication read.

## Bank maintenance

Each interviewer owns and maintains **only its own bank** — adding/refining questions from web research or post-session reflection, logged in that bank's changelog. The banks are **candidate-agnostic**: pure domain question sets, never tuned to this candidate's gaps or rehearsed answers. (That candidate-specific tuning is what `interview-capture` does on the *prep* side — never in the banks.) Product-sense and analytics banks now carry the canonical **round shapes** (4-phase product-sense / 4-part AT) so the interviewer drives the full arc, not isolated prompts.

---

## Files

- Agents: `.claude/agents/{ai-pm,behavioral-pm,product-sense-pm,product-analytics-pm}-interviewer.md` (all live).
- Banks: `mock-interview-bank-axis{3,2}.md` + `mock-interview-bank-axis1-{product-sense,analytics}.md` — this folder.
- Rubrics: [`mock-interview-rubrics.md`](mock-interview-rubrics.md) — round-type pass/fail library (this folder).
- Capture: `.claude/skill-modules/interview-capture.md`.
- Session log: [`practice-log.md`](practice-log.md).
- Per-session turn-logs: `session-logs/{date}-{competency}-turnlog.md` (transient relay; written by `/mock-interview` Step 2, read by `interview-capture`; gitignored).
