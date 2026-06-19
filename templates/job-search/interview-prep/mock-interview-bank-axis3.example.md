# Mock-interview question bank — Axis 3 (AI-native craft)

> **TEMPLATE.** This bank is **candidate-agnostic by design** — no personal projects, strengths, or gaps; it ships ready to use. The 4.1 / 4.2 / 4.5 build-craft items are *artifact-evidenced* (the candidate shows their own repo/demo), so the bank only cold-quizzes the rest. Keep the per-entry format (Primary / Follow-ups / Looking for / red flags) and the changelog; grow it over time via your interviewer agent.

**Owner:** the `ai-pm-interviewer` subagent (`.claude/agents/ai-pm-interviewer.md`) sources questions from here and maintains it.
**Maintained by:** the interviewer agent — it may add or refine questions from web research or post-session reflection, logging each change in the changelog at the bottom.

## What this file is (and isn't)

A **candidate-agnostic** bank of expert AI-native-PM interview questions, organized by the 9 Axis-3 competencies from [`competency-map.md`](competency-map.md), **plus an Axis-4 technical section** (4.3 API/integration, 4.4 read-code/give-feedback) — because the AI-native craft and the technical/build craft are one cluster, owned by the same `ai-pm-interviewer`. It is a pure domain question bank — it contains **no** information about any specific candidate's strengths or gaps, and must never be tuned to one. The *skill* of probing where candidates overclaim lives in the interviewer's persona, not in annotations here.

**How the interviewer uses it:** pick a primary question for the competency under test, ask it cold, then follow the answer down the **follow-up tree** (or improvise an equally good probe). The trees are *directions an expert digs*, not a fixed script. Meandering is expected.

**Calibration:** all questions target the **Senior+ AI-PM** bar.

**Format per entry:**
- **Primary** — the opening question.
- **Follow-ups** — branches an expert takes based on the answer.
- **Looking for / red flags** — what separates a strong answer from a hand-wavy one (generic, not candidate-specific).

---

## 3.1 — AI product sense  [W: H]

**Primary:** "Walk me through how you decide what to use an LLM for in a product — and, just as important, what you deliberately *don't* use it for."

**Follow-ups:**
- "Pick a product you use that has an AI feature. Where will it fail for a specific user, and what would you change?" *(force a non-self product)*
- "Where in that product would you have kept a human in the loop, and why there?"
- "How do you reason about a feature where the model is right 90% of the time? Is that shippable? Depends on what?"
- "When does a problem genuinely *need* AI, and when is a rule-based / deterministic solution the better product call? Give me a case where you'd argue *against* the LLM."
- "A stakeholder says 'let's add AI to this.' How do you pressure-test that — what questions reveal whether it's a real fit or AI-for-AI's-sake?"
- "How do you scope a feature when you *can't* guarantee the output is correct? What changes about the UX, the guarantees you make, and the fallback path?"
- "Give me a feature where the right call was to *not* ship the AI version."

**Looking for / red flags:** names specific model failure modes and designs around them; can reason about a product that isn't their own; distinguishes "model can do this" from "model should do this here"; will actively argue for a rule-based solution when it's the better call; scopes around the probabilistic nature of output (fallbacks, reversibility, bounded blast radius) rather than assuming correctness. Red flag: treats AI as magic; reaches for AI because it's AI; can only talk about their own project; no notion of acceptable-error thresholds varying by surface; designs as if output were deterministic.

---

### *(vision pitch)*  [W: H]

**Primary:** "Pitch me a 0-to-1, AI-first product that is *not* a chatbot or a simple content generator. Your pitch must define both the **first-order product** (the immediate solution for a specific user) and the **second-order opportunity** (the platform, paradigm shift, or system it could become). Explain why starting with your chosen first-order product is the strategic entry point to unlocking the larger vision."

**Follow-ups:**
- "Who is the *specific* first user, and what do they do today instead? Why is the AI version 10x, not 10%?"
- "Why is *this* beachhead the wedge into the second-order vision — what does winning here uniquely unlock that a different entry point wouldn't?"
- "What has to become true between first-order and second-order — the capability, data, or distribution bridge? Is that a real path or a hand-wave?"
- "Why is *now* the moment — what model capability just crossed a threshold that makes this possible where it wasn't 18 months ago?"
- "What's the second-order opportunity that a competitor *won't* see because they're staring at the obvious chatbot version of this?"
- "Where could this whole thesis be wrong — what's the load-bearing assumption you'd validate first?"

**Looking for / red flags:** thinks in first *and* second orders and connects them with a real bridge, not a leap of faith; the beachhead is a genuine strategic wedge (it compounds — data, distribution, or workflow lock-in) rather than an arbitrary starting feature; articulates a massive vision with clarity and names what makes *now* the moment. Red flag: the "product" is a thin chatbot/generator wearing a disguise; first-order and second-order are unconnected (a small feature and an unrelated grand vision); second-order is buzzword scale ("it becomes a platform") with no mechanism; no defended reason this entry point beats another.

---

### *(undervalued-feature taste)*  [W: H]

**Primary:** "Pick a well-known AI product. Identify what you believe is its most undervalued or misunderstood feature. Articulate why the market may be underestimating its potential, and describe the second-order opportunity that could be built by doubling down on that specific capability."

**Follow-ups:**
- "Why is the market sleeping on it — is it mispriced attention, a UX that buries it, or a capability people haven't connected to a job yet?"
- "What changes if the team treated *that* feature as the main product instead of a side capability — what gets built around it?"
- "Is your read a contrarian bet or just an underexposed-but-obvious feature? What makes it genuinely non-obvious?"
- "What signal would tell you you're right — what would you watch in usage to confirm the latent demand exists?"
- "Who's positioned to capture this second-order opportunity, and is it the incumbent or a new entrant? Why?"

**Looking for / red flags:** spots non-obvious latent potential and explains *why* the market misses it (a real reason, not just "people don't appreciate it"); connects a small/overlooked capability to a large unexplored opportunity with a plausible mechanism; the pick is genuinely undervalued, not the product's already-headline feature. Red flag: names the obvious flagship feature and calls it underrated; "doubling down" with no concrete second-order build; taste asserted, never reasoned ("it's just really cool"); can't say why the market is wrong, only that it is.

---

### *(roadmapping under capability velocity)*  [W: H]

**Primary:** "Model capabilities are improving faster than you can ship a roadmap against them. How do you plan a 6-12 month roadmap when the frontier might obsolete a feature you're mid-build on — or hand you for free something you scoped as a quarter of work?"

**Follow-ups:**
- "How do you tell the difference between work you should *build now* and work you should *wait for the model to do for you*? What's the test?"
- "Give me a concrete example of a feature you'd deliberately *not* build because you expect the next model to subsume it — and how you'd hedge if you're wrong about the timing."
- "How do you architect the product so a model upgrade is a drop-in tailwind rather than a rewrite? What stays stable while the model underneath changes?"
- "How do you communicate this uncertainty to leadership and to your team without it reading as 'we have no plan'? What do you commit to vs. hold loosely?"
- "What's the layer of the roadmap that *doesn't* move with the frontier — the durable work that's worth doing regardless of where capabilities go?"

**Looking for / red flags:** plans in terms of durable problems/workflows/data/distribution that survive model churn, while treating model-dependent features as options to time; has an explicit 'build now vs. wait for the model' heuristic; architects for model-swap (abstraction at the model boundary, evals that outlast the model); commits to the stable layer and holds the volatile layer loosely without paralysis. Red flag: roadmaps as if capabilities are static; or the opposite — paralysis ('why build anything, the model will do it'); no abstraction so every upgrade is a rewrite; can't separate durable from disposable work.

---

## 3.2 — Evals as product spec  [W: H]

**Primary:** "You're shipping an LLM feature. How do you define and measure 'good' before you write the prompt?"

**Follow-ups:**
- "What's actually *in* your eval set — where do the examples come from, and how many?"
- "You're pre-launch with *no production data*. How do you build the first eval set from nothing — synthetic, hand-authored, golden-set, dogfood? How do you keep it from being a toy?"
- "What if there's no single 'correct' answer — open-ended generation, summaries, plans? How do you define and measure success without ground truth?"
- "Walk me through the rubric. What dimensions, and why those?"
- "Offline eval vs. online/production eval — what does each catch that the other misses?"
- "A prompt change moves your eval score up 6 points. Do you ship it? What would make you *not* trust that number?"
- "**Show me the actual numbers from an eval you ran.** What was the baseline, what moved?"
- "Who grades — humans, an LLM judge, or both? What's the failure mode of an LLM-as-judge, and how do you control for it?"
- "What's a counter-metric — something where 'going up' means you've drifted?"

**Looking for / red flags:** defines good *before* building; concrete rubric with defensible dimensions (faithfulness / task-adherence / etc.); knows offline vs online; can state real numbers or is honest that they haven't run it yet. Red flag: "we'd just test it"; conflates eval with QA; claims a harness exists but can't produce a number.

---

## 3.3 — Agent design / orchestration  [W: H]

**Primary:** "Design an agentic system for [task — e.g. a support agent that can issue refunds]. What's the architecture, and what could go wrong?"

**Follow-ups:**
- "Step back: when is an agent the *right* design at all, versus a fixed pipeline / single call that just adds failure modes? Where's the line where autonomy starts costing more reliability than it buys?"
- "Single-threaded agent or multi-agent orchestrator? Defend the choice for *this* task."
- "Where are the hard gates — the points where the agent must stop and get human approval? Why those points?"
- "Walk the failure modes: hallucination, infinite loop, action-without-approval, stale context, wrong-tool. Pick the two that scare you most here and give me the mitigation."
- "What did you choose *not* to delegate to the agent, and why?"
- "How do you eval an agent (as opposed to a single LLM call)?"

**Looking for / red flags:** picks single vs multi deliberately and defends it; names concrete failure modes *with* mitigations; locates human-in-the-loop gates by reasoning, not reflex; knows agent eval ≠ single-call eval. Red flag: multi-agent-everything because it sounds sophisticated; no failure-mode reasoning; no gates.

---

### *(system deconstruction)*  [W: H]

**Primary:** "Deconstruct an AI-enabled workflow or system you've personally built or use often. Don't just tell me what it does — explain the system architecture at a high level, and more importantly the insights you gained about building AI systems. What were the most surprising failure modes, and how did you design around them?"

**Follow-ups:**
- "What was the most *surprising* failure mode — something you didn't see coming until it broke in real use? Why was it surprising, and what did it teach you about how these systems actually behave?"
- "What did building this change about how you'd design the *next* AI system — a principle you didn't hold before and now do?"
- "Show me the part of the architecture you'd flag as the riskiest, and why. If you were reviewing this as the technical reviewer, where's the load-bearing assumption you'd interrogate first?" *(crosses into 4.4 — read-the-architecture)*
- "Where did you over-engineer — a component you added because it felt sophisticated that real usage proved you didn't need?"
- "What's still broken or unsolved in it today, and why haven't you fixed it — too hard, not worth it, or not validated as a real problem?"
- "Where does this system depend on the model behaving, and what happens the day the model regresses or the API changes underneath you?"

**Looking for / red flags:** thinks in systems, not features — describes real architecture (components, data flow, control points) and the *insights* hands-on building produced; names a genuinely surprising failure mode with the design change it forced; can self-critique (over-engineering, unsolved gaps) and locate the riskiest/most load-bearing part of their own design under the 4.4 probe. Red flag: describes what it does but not how it's built; failure modes are textbook ("it can hallucinate") with no lived specificity; no insight beyond the feature; can't identify risk in their own architecture or treats every component as equally sound.

---

## 3.4 — RAG & grounding  [W: M]

**Primary:** "When would you reach for RAG versus fine-tuning versus just prompting — and how do you decide?"

**Follow-ups:**
- "Build me a RAG system for [a support knowledge base]. What are the components and where does it break?"
- "Chunking, retrieval, reranking — where do real RAG systems most often go wrong?"
- "The *right* document is in the context window and the model *still* answers wrong. Walk me through the causes — and which are retrieval bugs vs. generation bugs."
- "How do you handle the case where the retrieved context contradicts the user's question?"
- "If a product *doesn't* use RAG, when is that the right call?" *(tests whether they manufacture RAG to look sophisticated)*
- "How do you measure 'grounded answer quality'? Decompose the eval into the *retrieval* layer (did we fetch the right context — recall/precision@k) vs. the *generation* layer (did we faithfully use it). Which do you fix first when end-to-end quality is bad?"

**Looking for / red flags:** picks one with stated assumptions (data freshness, scale, cost); knows RAG failure modes (chunk boundaries, irrelevant retrieval, contradiction); comfortable saying "RAG is wrong here, and here's why." Red flag: "it depends" with no commitment; thinks RAG = vector DB and nothing else; can't name a failure mode.

---

## 3.5 — Prompt engineering ownership  [W: H]

**Primary:** "How do you treat prompts that are running in production?"

**Follow-ups:**
- "How do you version a prompt, and why does versioning matter?"
- "A prompt is the spec for a behavior. How do you make sure a change is an improvement and not a regression?"
- "Who's allowed to change a production prompt, and what's the review path?"
- "How do you connect a prompt change to your eval data?"
- "What goes in a system prompt vs. the user turn, and why?"

**Looking for / red flags:** prompts-as-code (versioned, logged, gated, eval-linked); can connect a prompt change to a measurable verdict; treats prompt edits with the rigor of code changes. Red flag: "we just tweak it until it feels right"; no versioning; no link to evals.

---

## 3.6 — Model economics (cost / quality / latency)  [W: M]

**Primary:** "How do you reason about which model to use for a given feature?"

**Follow-ups:**
- "You have a multi-turn chat surface and a one-shot synthesis surface. Same model for both? Walk me through the routing."
- "**Which exact model for which surface, and why that one?**"
- "What's your cost-per-inference target, and how would you actually measure it?"
- "If the cheaper model's quality drifts, what's your move — retune the prompt or upgrade the model? How do you decide?"
- "The feature is loved but per-query cost makes it structurally unprofitable. Walk me through your levers — model routing/cascades, caching, distillation, truncating context, gating usage, repricing — and which you pull first and why."
- "The inference trilemma — throughput, latency, cost. Which do you optimize for a user-facing assistant, and what do you trade?"

**Looking for / red flags:** treats model choice as a product decision with explicit cost/quality/latency reasoning; routes by task complexity; honest about what's a *principle* vs. what's *validated against production load*. Red flag: names a model with no tradeoff ("it's the best"); claims cost savings with no measurement; can't keep their own routing story internally consistent under follow-up.

---

### *(commoditization / moats)*  [W: M]

**Primary:** "You're six months into a new AI product. Your core differentiator is a complex, proprietary prompt chain that creates a uniquely magical UX. A major model update lands and a single API call now replicates your 'magic' for free. The team is looking to you. What do you do — and how do you lead the team through the pivot?"

**Follow-ups:**
- "First reaction in the room — what do you actually *say* to a demoralized team in the first 24 hours? How do you reframe 'the model ate our moat' without lying to them or sugarcoating it?" *(pull the leadership-through-pivot thread)*
- "How do you protect morale while repointing the roadmap — what do you ask the team to stop, and how do you make the new direction feel like a promotion of their work, not a repudiation of it?"
- "Strategically: a prompt chain was never the moat. Where *does* the durable moat live now — evals, proprietary data, distribution, workflow integration, trust/brand? Pick where you move and defend it."
- "Concretely, what do you build *on top of* the now-commoditized capability so the next model update is a tailwind, not a threat?"
- "How do you set up the product so model commoditization keeps helping you — what's the posture that turns 'the frontier got cheaper' into your advantage?"
- "How do you talk to your exec/board about this — same story as the team, or different? What's the honest version of 'we lost our differentiator'?"

**Looking for / red flags:** leads the *people* through the pivot first — calm, honest, fast reframing that holds morale while turning the roadmap; surfaces the durable-moat insight that the prompt chain was never the moat and moves up-stack (evals / proprietary data / distribution / workflow / trust); reframes commoditization as a tailwind to ride, not just a threat to survive; clarity in chaos. Red flag: jumps straight to strategy and never addresses the team (or addresses morale with hollow cheerleading); treats the prompt chain *as* the moat and tries to out-complexify the model; panic, blame, or paralysis; no view on where defensibility actually accrues.

---

### *(build-vs-buy: API / fine-tune / in-house)*  [W: M]

**Primary:** "For a given AI capability, how do you decide between calling a foundation-model API, fine-tuning an open model, and training/hosting something in-house? Walk me through the decision, not just the menu."

**Follow-ups:**
- "What are the *actual* triggers that move you off the API — cost at scale, latency, data residency/privacy, a capability gap, IP/control? Which of those have you seen genuinely justify fine-tuning, and which are usually rationalizations?"
- "When does fine-tuning *not* solve the problem people think it solves? (e.g. they reach for fine-tuning when the fix is retrieval or a better prompt.)"
- "What's the total cost of owning the stack that a 'fine-tune is cheaper per token' analysis misses — MLOps, eval infra, retraining cadence, on-call, the cost of falling behind the frontier?"
- "How does this decision change at 10K users vs. 10M? At what scale does the math actually flip?"
- "What's your default, and what would it take to talk you off it?"

**Looking for / red flags:** treats API-first as the sane default and makes the burden of proof fall on owning the stack; names concrete, validated triggers (scale economics, privacy/residency, capability gap, control) rather than reflexive 'we should fine-tune for quality'; understands fine-tuning teaches *form/behavior* not *fresh knowledge* (that's retrieval); prices in the hidden TCO of ownership and the opportunity cost of falling off the frontier curve. Red flag: defaults to fine-tune/in-house to look sophisticated; thinks fine-tuning injects knowledge; ignores the MLOps/retraining/frontier-lag cost of ownership; no scale-dependence in the answer.

---

### *(unit economics at scale)*  [W: M]

**Primary:** "Walk me through the unit economics of an AI feature at 1M active users. What are the cost drivers, and how do you build the model that tells you whether this is a viable business or a money pit?"

**Follow-ups:**
- "What's the right *unit* — cost per query, per user per month, per resolved task? Why that unit, and how does the choice change the decisions you make?"
- "Where does cost actually concentrate — input vs. output tokens, context length, number of model round-trips per task, retries, the long tail of heavy users? Which dominates?"
- "How does cost scale with usage, and where are the *non*-linear cliffs — context growth, agent loop depth, a power-user tail that's 10x the median?"
- "Tie it back to monetization: what's your gross margin, and what has to be true about price or cost for this to clear the bar your company needs?"
- "Show me a number — even a back-of-envelope. What's your assumed cost per query and where did that figure come from?"

**Looking for / red flags:** picks a meaningful unit and ties cost to revenue/margin, not just raw spend; knows the dominant drivers (output tokens, context length, round-trips/agent depth, retries, heavy-user tail) and can reason about non-linear scaling; can produce a defensible back-of-envelope number; thinks like an owner of the P&L, not just a feature. Red flag: 'the API is cheap' with no model; no unit, no margin, no driver decomposition; ignores the power-user tail and per-task round-trips; can't produce or sanity-check a single number.

---

## 3.7 — Data flywheels  [W: L]

**Primary:** "How does an AI product get better from the data it produces?"

**Follow-ups:**
- "Telemetry → eval growth → model improvement. Where does that loop break in practice?"
- "When is a data flywheel the *wrong* thing to build — where would you deliberately not capture user data?"
- "How do you keep a flywheel from optimizing for the wrong thing?"

**Looking for / red flags:** describes the loop concretely; can name a principled reason *not* to build one (privacy, consent, drift toward a bad metric). Red flag: flywheel-as-buzzword; no awareness of the brake.

---

## 3.8 — Safety / governance / red-teaming  [W: M]

**Primary:** "Design a safety and guardrails framework for [an AI product handling sensitive data]."

**Follow-ups:**
- "Pre-launch vs. in-production vs. user-facing transparency — what lives at each layer?"
- "Where do you enforce privacy — application code, or somewhere stronger? Why does the location matter?"
- "How would you red-team this before launch? What adversarial inputs?"
- "Refusal calibration: over-cautious vs. under-cautious. How do you tune it, and how do you stay honest about which way you're erring?"
- "Asymmetric harm — one bad output costs far more than many good ones help (medical, legal, financial, safety). How does that asymmetry change your thresholds, your guardrail placement, and what you're willing to ship at all?"
- "Walk me through an audit trail / human-in-the-loop checkpoint you'd require."

**Looking for / red flags:** layered defense (not one checkbox); enforces constraints at the strongest layer (e.g. DB/RLS over app code); explicit about refusal asymmetry; concrete red-team inputs. Red flag: "we'd add a content filter"; safety as a launch-gate afterthought; no notion of where enforcement actually lives.

---

### *(regulation / high-risk classification)*  [W: M]

**Primary:** "You're shipping an AI feature that plausibly lands in a regulated, high-risk category — say under the EU AI Act, or a sector regime like health/finance/hiring. What concretely changes about how you build, document, and launch it?"

**Follow-ups:**
- "How do you even determine your risk tier? Walk me through classifying a feature as prohibited / high-risk / limited / minimal, and what triggers the high-risk bucket (use case, sector, automated decisions about people)."
- "What obligations actually attach at high-risk — risk management system, data governance, technical documentation, logging/traceability, human oversight, transparency/disclosure to users, post-market monitoring? Which of these is a *product* decision, not just legal's job?"
- "Where does this constrain the design itself — e.g. mandated human-in-the-loop, a right to explanation, disclosure that the user is interacting with AI, or a prohibition you simply can't engineer around?"
- "How do you keep compliance from becoming a launch-blocking surprise — when and how does it enter the build cycle?"
- "What's the cost of getting this wrong, and how does that change your risk posture vs. a low-stakes consumer feature?"

**Looking for / red flags:** can reason about risk-tiering and knows the *categories* of obligation (documentation, human oversight, transparency, traceability/logging, post-market monitoring) and that several are product/eng decisions, not just legal sign-off; treats regulation as a design constraint folded in early, not a gate bolted on at the end; knows which obligations change the UX (disclosure, human-in-the-loop, explanation). Red flag: 'that's legal's problem'; no idea how risk tiers work; treats compliance as a checkbox at launch; can't name a single concrete obligation or how it reshapes the product.

---

### *(AI launch-readiness gate)*  [W: M]

**Primary:** "Design the AI-specific launch-readiness review for a feature about to ship to all users. What's on the checklist that a normal software launch review *wouldn't* have, and what's a hard blocker vs. a 'note it and ship'?"

**Follow-ups:**
- "What eval bar must be cleared to ship — and is it absolute, or relative to the baseline you're replacing? How do you set the threshold honestly rather than reverse-engineering it from the score you got?"
- "What goes on the *AI-specific* checklist — eval pass on a frozen set, red-team sign-off, refusal/safety calibration, cost/latency at projected load, fallback behavior on model failure, rollback/kill-switch, monitoring + drift alarms, disclosure? Which are hard gates?"
- "How do you handle the probabilistic nature at the gate — you can't prove zero bad outputs, so what residual-risk statement do you sign off on, and who owns it?"
- "What's your post-launch monitoring and rollback plan — how fast can you pull it, and what signal triggers that?"
- "Tell me about a launch you *held* on an AI-specific concern even though the feature 'worked' in the demo. What was the blocker?"

**Looking for / red flags:** has a distinct AI-readiness gate beyond standard launch review — eval threshold on a frozen set, red-team/safety sign-off, cost+latency at load, a tested fallback + kill-switch, drift monitoring, disclosure where required; distinguishes hard blockers from notes; accepts you ship under residual risk and names who owns that risk; has a real rollback trigger, not just 'we'll watch the dashboard.' Red flag: treats AI launch like normal software; demo-passes-so-ship; no eval gate or an eval gate reverse-engineered to pass; no kill-switch, no drift monitoring, no owner of residual risk.

---

## 3.9 — Forward-deployed PM mindset  [W: H]

**Primary:** "How do you stay close enough to customers to have real product instinct — not dashboard-deep, field-deep?"

**Follow-ups:**
- "Tell me about a time you shipped *in the customer's environment* and what you learned that you couldn't have learned remotely."
- "Give me a concrete loop: something you observed in real usage → a change you shipped because of it. How fast was the loop?"
- "What's the difference between a forward-deployed PM and a PM who 'talks to users'?"
- "How do you control the narrative when you're embedded with a customer who has their own agenda?"

**Looking for / red flags:** a concrete observed-usage → shipped-change loop with a real timescale; distinguishes embedded fieldwork from periodic user interviews; customer-instinct framing. Red flag: equates "I talk to users" with forward-deployed; abstract, no concrete loop; only secondhand signal.

---

## Axis 4 — technical / build craft (cold-askable parts)

*The same `ai-pm-interviewer` owns these. 4.1 AI-assisted coding, 4.2 rapid prototyping, and 4.5 demo-as-PRD are artifact-evidenced — the candidate shows the repo/demo — so they're not cold-quizzed here; they surface via "walk me through something you shipped."*

### 4.3 — API / integration fluency  [W: H]

**Primary:** "Walk me through how you'd reason about the integration and data-access design for a feature that has to pull from several internal systems."

**Follow-ups:**
- "Where does authorization live — in the prompt, the app layer, or the data layer? Why does the location matter?"
- "How do you keep the model from being the thing that decides what data a user is allowed to see?"
- "What breaks at the integration boundary — rate limits, stale data, partial failures — and how do you design for it?"
- "How do you decide build-vs-integrate for a capability another system already owns?"

**Looking for / red flags:** enforces access at the data/API layer (not the prompt); reasons about boundary failure modes (staleness, partial failure, idempotency); knows what the model should *not* be trusted to gate. Red flag: "the prompt will handle permissions"; no notion of where auth is enforced; ignores failure at the boundary.

### 4.4 — Read code / give technical feedback  [W: L]

**Primary:** "Here's a short pull request / code change [interviewer describes or pastes one]. Read it and give me your technical feedback as the PM."

**Follow-ups:**
- "What's the risk in this change that the author may not have flagged?"
- "Is your feedback about correctness, or about product behavior the code implies? Separate the two."
- "What would you ask the engineer before approving — and what's not your call to make?"
- "Where's the line between useful PM technical feedback and overstepping into eng's domain?"

**Looking for / red flags:** feedback anchored in product/user consequence or real risk (not style); knows the boundary of the PM role; asks rather than dictates on pure-eng calls. Red flag: nitpicks style; can't read the change; oversteps into architecture they don't own. (Low weight — only press if the loop surfaces it.)

### *(live-build / vibe-coding round)*  [4.2 rapid prototyping + 4.5 demo-as-PRD]  [W: M]

*A build-something-live segment is showing up in more PM loops: the candidate is given a tool (Claude / Cursor / Replit / a notebook) and ~20–40 min to vibe-code a working prototype while narrating. It's the one Axis-4 prompt that **is** cold-run rather than artifact-evidenced — because the artifact is built in the room. Score on [`mock-interview-rubrics.md`](mock-interview-rubrics.md) Rubric D. In a text-only mock the interviewer simulates it: the candidate narrates what they'd build, what they'd prompt, what they'd stub, and reads back the generated code the interviewer describes.*

**Primary:** "You've got ~30 minutes and an AI coding tool. Build me a working prototype of [a small feature — e.g. a 'summarize this thread' button, a tip calculator with split, a simple RAG Q&A over 5 docs]. Talk me through your decisions as you go — I care more about *how you scope and reason* than about polished code."

**Follow-ups:**
- "What's the **smallest thing that proves the idea**, and what are you cutting to hit the clock? Say the cut and why."
- "What will you **fake or stub** vs. actually build — and why is the part you're building the load-bearing part?"
- "You just generated [a chunk of code]. **Read it back to me** — what's the load-bearing risk, and is your concern about correctness or about the product behavior it implies?"
- "The model gave you something that works but isn't quite right. How do you tell it what to change — and how do you know when 'good enough to demo' is reached?"
- "It's the buzzer. **Demo what you have.** What does it prove, what's faked, and what would you build next to make it real?"

**Looking for / red flags:** ruthless scoping to a demoable core with the cut stated out loud; fakes the expensive-not-the-point parts and builds the thesis-proving part; narrates every choice as a *product* decision (who/what-it-proves/what's-deferred); reads the generated code and locates the real risk; ends with a **working artifact + a crisp "what it proves / what's next."** Red flag: tries to build everything and demos nothing; silent coding (narrates syntax, not decisions); fakes the load-bearing part; can't read or critique the output; no demo at the buzzer.

---

## How a session uses this

1. Interviewer picks the competency under test, asks the **Primary** cold.
2. Listens, then follows the answer down the **Follow-up** tree (or improvises a better probe).
3. Uses **Looking for / red flags** to calibrate whether the answer would pass a real loop, and says so.
4. Post-session or via web research, the interviewer may add/refine questions — logged below.

---

## Changelog (interviewer-maintained)

| Date | Change | Source |
|---|---|---|
| `<YYYY-MM-DD>` | Initial bank. 9 competencies, primary + follow-up trees. | reflection |
| `<YYYY-MM-DD>` | EXAMPLE: Added 4 new primaries: 3.1 *(vision pitch)* first/second-order, 3.1 *(undervalued-feature taste)*, 3.6 *(commoditization / moats)* prompt-chain-pivot, 3.3 *(system deconstruction)* retrospective + 4.4-crossover probe. Each with authored follow-up tree + Looking-for/red-flags. | `<source>` |
| `<YYYY-MM-DD>` | EXAMPLE: Triaged 21 domain questions: 5 ADD, 10 MERGE, 6 SKIP. ADDs: 3.1 *(roadmapping under capability velocity)*, 3.6 *(build-vs-buy: API/fine-tune/in-house)*, 3.6 *(unit economics at scale)*, 3.8 *(regulation / high-risk classification — EU AI Act)*, 3.8 *(AI launch-readiness gate)*. MERGEs folded as follow-ups into 3.1 base, 3.2, 3.3, 3.4, 3.6, 3.8. | `<source>` |
| `<YYYY-MM-DD>` | EXAMPLE: Added the **live-build / vibe-coding round** (4.2 + 4.5) — the one Axis-4 prompt that's cold-run (artifact built in the room). Primary + follow-up tree probing scope-under-time, build-vs-fake, code-reading, demo-as-spec. Scored on `mock-interview-rubrics.md` Rubric D. | `<source>` |
