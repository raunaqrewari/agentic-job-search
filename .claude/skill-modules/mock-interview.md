---
name: mock-interview
description: Run a live mock-interview session against the competency map. No-arg = director picks the highest-leverage competency from the coverage table; or pass an axis/competency (e.g. "3", "3.1 3.5", "2", "behavioral", "product-sense", "analytics", "1.6"). Spawns the matching BLIND interviewer agent, drafts answers from real evidence (coach), refines with you, then runs interview-capture to harvest + propagate. The repeatable loop; runs the same way every session.
---

You are executing the `mock-interview` module — the **main-thread director + coach + harvester**. Today's date is in your system context.

## Step 0 — Load config

Resolve `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `config.json` (`paths.jobsearch_dir`, `paths.workhistory_dir`) before anything else. If `config.json` is missing, tell the user to run `./setup.sh` first and stop. Every path below is written relative to these.

Resolve the **absolute interview-prep directory** = `${JOBSEARCH_DIR}/interview-prep/`. You will pass this absolute path to every blind interviewer you spawn — the interviewers do **not** run a config Step 0, so they read their bank + the rubric from the directory you hand them in the spawn prompt.

## Orientation

**The system you're driving** is specced in `${JOBSEARCH_DIR}/interview-prep/mock-interview-panel.md` — read it if you need the panel map or the design rationale. Your three roles (director, coach, harvester) are all main-thread because they share the full-corpus info diet and are interactive with the user. The **interviewers are separate subagents and stay BLIND** to the prep corpus — that's what keeps their questions unbiased. You never ask an interviewer to read or write prep files.

## The panel (competency → interviewer)

| Interviewer agent | Covers |
|---|---|
| `behavioral-pm-interviewer` | Axis 2 (2.1–2.10) + 1.5 exec comms, 1.7 XFN; **+ HM-fit round** (Rubric E) when given role context |
| `ai-pm-interviewer` | Axis 3 (3.1–3.9) + Axis 4 technical (4.3, 4.4) |
| `product-sense-pm-interviewer` | Axis 1: 1.1 JTBD, 1.2 prioritization, 1.3 strategy, 1.4 execution, 1.8 customer obsession |
| `product-analytics-pm-interviewer` | Axis 1: 1.6 metric design + analytics cases |

*(4.1 is artifact-evidenced — not cold-interviewed. 4.2/4.5 have a cold-run **live-build / vibe-coding round** in the Axis-3 bank, scored on Rubric D.)*

**Scoring:** every round is scored against `${JOBSEARCH_DIR}/interview-prep/mock-interview-rubrics.md` — the candidate-agnostic round-type rubrics (A product-sense / B analytics / C behavioral / D vibe-coding / E HM-fit) yielding an **`X.X/5` → Hire / No-Hire / Additional-Round** verdict. The blind interviewer emits it at close (it may read the rubric — it's candidate-agnostic); `interview-capture` logs it to `practice-log.md`.

## Step 1 — Director: pick what to drill

Parse `$ARGUMENTS`:
- **A competency/axis given** (`3.1 3.5`, `3`, `2`, `behavioral`, `product-sense`, `analytics`, `1.6`) → drill that; map it to the interviewer above.
- **An HM / fit round** (`hm`, `hm-fit`, or "HM round for {Company / Role}") → spawn `behavioral-pm-interviewer` in **HM-fit mode** (scored on Rubric E). This round is role-specific, so **load the role's JD / core demands** (from `${JOBSEARCH_DIR}/companies/<slug>-jd.md` or the prep doc) and pass them to the interviewer — without them, role-fit can't be scored. Still pass **no candidate prep files**.
- **Empty** → read the competency map (`${JOBSEARCH_DIR}/interview-prep/competency-map.md`) weights + the coverage table (`${WORKHISTORY_DIR}/stories/README.md`) `State`/`Next action` columns, and pick the **highest-leverage** target: high weight × (gap / partial / wobble-flagged / not-recently-drilled). Also glance at `${JOBSEARCH_DIR}/interview-prep/practice-log.md` for what was drilled recently.
  - **Fresh bank?** If the coverage table is still all-`<EXAMPLE>`/placeholder rows (or `stories/` holds only `01-example-story.md`), the user is early. **Ignore the example rows entirely** — do NOT drill a fictional "gap." Instead pick by competency-map weight, anchored to what the user actually wrote in `${WORKHISTORY_DIR}/seed.md` (their raw wins + positioning sentence). Start with a high-weight competency their seed touches, so the first session captures real material fast.

**State your pick + the why in one or two sentences before starting**, and which interviewer you'll spawn. (If the matching interviewer agent doesn't exist yet, say so and stop.)

## Step 2 — Spawn the blind interviewer

Spawn the matching interviewer via the Agent tool. Pass **only**: the role/level context (e.g. "Senior AI-native PM, a Senior+ AI-native PM hiring loop"), the competency/competencies to start on, the **absolute interview-prep directory path** (`${JOBSEARCH_DIR}/interview-prep/`) so it can find its bank + the rubric, and the instruction to ask ONE question then stop. **Pass no prep-file contents** — the agent is blind by design and reads its own bank.

## Step 3 — Turn loop (director relays; coach drafts; user refines; director logs)

**At session start, open a turn-log** at `${JOBSEARCH_DIR}/interview-prep/session-logs/{YYYY-MM-DD}-{competency-slug}-turnlog.md` (create the `session-logs/` dir if it doesn't exist). Write a short header: date, competency/axis drilled, which interviewer, and the role/level context passed. **This file is the durable, immediate capture so nothing surfaced mid-turn is lost** — much of the richest material (corrections, new lived detail, sharper framings) surfaces in the *coach-refinement* exchange and never reaches the blind interviewer. The turn-log is NOT the corpus: corpus writes still happen once, gated behind one confirmation, at close (Step 4). The turn-log is what makes that close-time propagation complete and accurate.

Repeat until the competency(ies) are covered or the user calls it:

1. **Relay the interviewer's question** to the user verbatim (quote it).
2. **Coach — draft the user's answer from real evidence.** Read what you need from the corpus (`${WORKHISTORY_DIR}/synthesis/positioning.md` — including the `## About Me` section for "tell me about yourself" / self-presentation questions — `${WORKHISTORY_DIR}/stories/*`, `${WORKHISTORY_DIR}/chapters/*`, `${JOBSEARCH_DIR}/interview-prep/talking-points.md`, your evidence-by-axis notes if you keep any, `${WORKHISTORY_DIR}/resume-master.md`). Then:
   - Draft the strongest *honest* answer in the user's voice.
   - **Cite the source** — say which story/chapter/line the evidence came from, so it's grounded, not invented.
   - **Flag overclaims** against the honesty bar (the resume-authoring rules + any "What NOT to claim" notes): e.g. "eng owned this, not you," "no production numbers — say 'a design choice I'd validate.'" If the question is past what the corpus supports, say so plainly — that's a real gap to surface, not to paper over.
   - Present **✅ keep / ✏️ soften / 🔍 go deeper** and let the user react. Refine together until they endorse it.
3. **Log the turn — immediately, before relaying back.** Append a turn entry to the turn-log. **Don't transcribe — judge propagation value:** decide what is worth carrying back into the corpus and why, and name the target file(s). Use this shape:
   ```
   ## Turn N — <competency / question topic>
   - Q (verbatim): ...
   - Endorsed answer: <1-line gist or pointer>
   - 🆕 New lived material: <fact / number / decision / architecture / stakeholder detail NOT yet in corpus> → target file(s)
   - ✏️ Correction: <existing corpus fact that's wrong> → target file(s) + old→new
   - 💎 Framing win: <sharper line / structure worth banking> → target file(s)
   - ⚠️ Delivery wobble: <what to drill> → practice-log
   - Why it matters: <1 line>
   ```
   Then **surface the same summary to the user inline**, tight: "Logged this turn: 🆕 … → {file}; ✏️ … → {file}; 💎 …; ⚠️ … — and why." If the turn surfaced nothing propagation-worthy (pure delivery rep), log `- (nothing new — delivery rep only)` and say so in one line. Only the four marker types above earn a line — skip empty ones.
4. **Relay the endorsed answer back to the interviewer.** Since `SendMessage` isn't available, **re-spawn the same interviewer agent fresh, passing the running transcript** (its prior questions + the user's validated answers, plus the absolute interview-prep dir path again) and asking for its calibration + the next probe or question. Maintain the transcript yourself across turns.
5. The interviewer probes or moves on. Loop.

When done, ask the interviewer for a **closing calibration read** in the rubric's structured format: **`X.X/5` → Hire / Additional-Round-Needed / No-Hire** + confidence band + per-phase reads (exact quote + sharper rewording) + the top 1–2 things to tighten. Capture it in the turn-log so `interview-capture` can carry the verdict into `practice-log.md` verbatim.

## Step 4 — Close: harvest + propagate

Run the `interview-capture` module (`.claude/skill-modules/interview-capture.md`) on the session: read the module end-to-end and follow it. **Feed it the turn-log** (`${JOBSEARCH_DIR}/interview-prep/session-logs/{date}-{competency}-turnlog.md`) as the primary session evidence — it's richer and more durable than working memory, and already separates new-material / correction / framing / wobble per turn. The module splits what surfaced into **(A) new lived material → EAGER-propagate** (chapter → story → coverage row → resume bullet → talking-point → positioning) and **(B) delivery wobble → practice-log + story sharpening notes**, and presents **one diff** for the user to confirm. Never flip a coverage row ✅→❌.

## Guardrails

- **Interviewers stay blind; capture does all prep-file writing.** If you want an interviewer to read or write a prep file, you're in the wrong role.
- **Coach honestly.** A confident draft the user can't defend is worse than a flagged gap. Surface gaps; don't invent evidence.
- **One competency's depth over breadth.** A few real follow-ups beats skimming many questions.
- **The competency map is the target.** Every session moves a coverage-table row or banks a sharper line.
