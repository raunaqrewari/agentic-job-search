# Customization

The whole system is plain-text files you own. Adapt it by editing them — no code changes
needed. This guide covers the things people tune most, in rough order of impact:

1. [`config.json` — paths, filters, domains, bands](#1-configjson)
2. [`priorities.md` — the tier-gate and rank weights](#2-prioritiesmd-tier-gate--rank)
3. [`discovery.md` — what the daily sweep searches](#discovery-queries)
4. [Your positioning statements](#3-positioning-statements)
5. [Customizing the interview panel](#customizing-the-interview-panel)
6. [Automating the daily sweep](#automating-the-daily-sweep)

New here? Start with the [Quickstart](QUICKSTART.md) first. Paths below use the
`${JOBSEARCH_DIR}` / `${WORKHISTORY_DIR}` convention — both resolve from `config.json`.

---

## 1. `config.json`

`setup.sh` wrote this from `config.example.json`. It's gitignored, so edit it freely. The shape:

```json
{
  "name": "Your Name",
  "target_role": "Product Manager",

  "paths": {
    "jobsearch_dir": "~/job-search-os/job-search",
    "workhistory_dir": "~/job-search-os/work-history"
  },

  "hard_filters": {
    "discipline": "Product Manager",
    "exclude_disciplines": ["Program Manager", "Technical Program Manager"],
    "seniority": "Senior+",
    "location": "US-based; Remote-US or <your metro>",
    "anti_patterns": ["heavy cross-timezone coordination"]
  },

  "demonstrated_domains": [
    "D1: <e.g. Analytics, 3+ yrs>",
    "D2: <e.g. Enterprise / internal tools, 4+ yrs>",
    "D3: <e.g. AI / ML products>"
  ],

  "ideal_bands": [
    {"name": "<e.g. AI-native product>", "weight": 1.0},
    {"name": "<e.g. 0-to-1 / new product>", "weight": 0.8},
    {"name": "<e.g. senior enterprise PM>", "weight": 0.6}
  ],

  "integrations": {
    "use_linkedin_chrome": true,
    "use_gmail_alerts": true
  }
}
```

**Paths.** `jobsearch_dir` is read/write search state (queue, tracker, drafts). `workhistory_dir`
is your read-only career evidence. Use absolute paths or `~`. Moving a folder? Update the path
here and move the folder; nothing else references the location.

**Hard filters.** Anything failing a filter is dropped *before* scoring. `exclude_disciplines`
keeps adjacent titles out. `seniority` and `location` are matched against the JD.
`anti_patterns` are deal-breakers in the JD text. Make these strict — they save you from reading
roles you'd never take.

**Demonstrated domains.** The areas your work history *proves*. These **gate the tier** — a role
in one of these domains lands in the top tier. List only what you can defend in an interview.

**Ideal bands.** Aspirational directions, weighted 0–1. These drive **rank** and your daily slate,
not the tier. Raise a weight to see more of that kind of role near the top.

**Integrations.** Set either to `false` to turn off that half. With `use_gmail_alerts: false`,
`/job-search-discover` runs web/ATS only. With `use_linkedin_chrome: false`, skip `/job-search-pull`.

> Keep `priorities.md` in sync with `config.json`. `config.json` is the seed; `priorities.md` is
> the living version the agent reads and evolves. If you change a hard filter or domain, change it
> in both.

---

## 2. `priorities.md` (tier-gate + rank)

`priorities.md` lives in `${JOBSEARCH_DIR}`. It's the brain behind ranking. It **judges** roles;
`discovery.md` **finds** them. Sections:

- **`## Current focus`** — *you own this.* Hard filters, demonstrated domains, and ideal bands,
  in prose. This is what you tune.
- **`## Observed patterns`** / **`## Anti-patterns`** — *the agent owns these.* It writes them from
  your save/skip signals. Don't hand-edit; correct them with feedback instead.
- **`## Feedback log`** — an audit trail of every change, so you can see why the ranker shifted.

### Tuning the tier-gate

The tier is gated by **demonstrated-domain match only**. To change what reaches the top tier,
edit the demonstrated domains in `## Current focus`:

- **Too few top-tier roles?** Your domains may be too narrow. Broaden a domain (e.g. "Analytics"
  → "Analytics + data products") if you can genuinely defend the wider claim.
- **Top tier full of roles you don't want?** A domain is too broad or no longer your focus. Tighten
  or drop it.

### Tuning rank weights

Within a tier, rank is driven by the **ideal bands**. Order and emphasis in `## Current focus`
set the priority. Want more AI-native roles surfacing first? Make that band your strongest. The
daily slate is built from rank, so this directly changes what you see each morning.

### Teaching it by example

The fastest way to tune the ranker is to *use* it. `/job-search-pull` reads three signals and
updates `## Observed patterns`:

1. You manually saved a role on LinkedIn → strong positive.
2. You un-saved a role the agent had saved → strong negative.
3. Your prose feedback (in `priorities.md` or chat) → highest weight.

So: save the roles you like, un-save the ones you don't, and write a sentence in `## Current focus`
when your taste shifts. The ranker follows.

---

## Discovery queries

`discovery.md` (in `${JOBSEARCH_DIR}`) holds the query set `/job-search-discover` runs. It's
**role-first**: queries are built from *role attributes* — titles × differentiator keywords ×
hard-filter facets — not from a list of companies. It also includes a generic ATS liveness check
across Greenhouse, Ashby, Lever, Workable, SmartRecruiters, and Workday.

### Adding or editing queries

Open `discovery.md` and add lines to the query set. Good queries combine a title with a
differentiator and a facet, for example:

- `"Senior Product Manager" "0 to 1" remote US`
- `"Product Manager" "internal tools" OR "platform" <your metro>`
- `"AI Product Manager" "LLM" OR "agentic"`

Rules of thumb:

- **Too few results?** Loosen — drop a keyword, add an OR, widen location.
- **Too much noise?** Tighten — add an exclusion or a stronger differentiator. Remember the
  hard filters in `priorities.md` still drop bad matches *after* discovery, so you don't need
  perfect precision here.
- Keep queries role-attribute-based. If you find yourself listing company names, that signal
  belongs in your save/skip behavior, not the query set.

After editing, re-run `/job-search-discover` and check `queue.md`.

---

## 3. Positioning statements

Positioning statements live in `${WORKHISTORY_DIR}/positioning.md` and the drafter labels them
A–I. Each is a short paragraph framing you for one *kind* of role. `/job-search-draft` reads the
JD and picks the statement that fits, then builds the resume around it.

You don't write all nine up front. The [seed](../templates/work-history/seed.example.md) asks for
**one** positioning sentence — that becomes statement **A**. The rest (B–I) get written *for* you
by `interview-capture` as new domains surface in `/mock-interview` and real-interview debriefs.
The bank grows from being interviewed on it, not from a blank page.

You can still hand-write a statement any time you want to compete for an angle the loop hasn't
surfaced yet. For example:

- **A — 0-to-1 builder:** lead with shipping new products from nothing.
- **B — senior domain expert:** lead with depth in a specific domain.
- **C — scale / platform:** lead with systems used by large internal audiences.

Keep each statement honest and specific — it sets the frame for the whole resume.

---

## Customizing the interview panel

`setup.sh` scaffolds a full mock-interview system under `${JOBSEARCH_DIR}/interview-prep/`:
four blind interviewer agents, a competency map, the panel spec, scoring rubrics, and question
banks. `/mock-interview` runs a blind interviewer against it; `interview-capture` writes what
surfaces back into your bank. Three things are worth tuning.

### The competency map

`interview-prep/competency-map.md` is the single source of truth for *what to prep against* — the
prep audit, curriculum, stories index, and talking-points all read from it. It ships as a
**skeleton**, opinionated toward an AI-native PM role: four axes (classical PM craft, behavioral,
AI-native craft, code/shipping fluency), competency rows with stable IDs (1.1, 3.2, …), and an
H/M/L weight scheme.

You maintain it by hand. Adapt it to your discipline:

- **Different discipline?** Rework the axes. The structure — axes → weighted rows with IDs — is
  what matters, not the AI-PM taxonomy. Keep the IDs stable; the banks and coverage table
  reference them.
- **A target JD emphasizes something you don't track?** Add a row, or bump a weight. Weights are
  the dial that decides what `/mock-interview` drills first.
- Keep the structure and weights **candidate-agnostic**; put your own evidence and coverage in the
  cells.

### The four interviewers

The panel (`interview-prep/mock-interview-panel.md`) maps each axis to its own blind interviewer
agent, with no gaps and no double-coverage:

- `ai-pm-interviewer` — Axis 3 (AI-native craft) + the technical Axis-4 rows.
- `behavioral-pm-interviewer` — Axis 2 (behavioral/leadership) + the leadership-flavored Axis-1
  rows; doubles as the hiring-manager fit round.
- `product-sense-pm-interviewer` — Axis 1 product sense (JTBD, prioritization, strategy, execution).
- `product-analytics-pm-interviewer` — Axis 1 analytics (metric design + analytics cases).

The interviewers stay **blind** — they never read your prep, so their questions can't be gamed.
If you change which axes exist, update this map so every competency still has exactly one owner.

### The question banks

Each interviewer owns one bank (`mock-interview-bank-axis*.md`) and **self-grows it** — adding and
refining questions from web research and post-session reflection, logged in that bank's changelog.
The banks are **candidate-agnostic**: pure domain question sets, never tuned to your gaps. (The
candidate-specific tuning happens on the *prep* side, via `interview-capture` — never in the banks.)
You can seed a bank with questions you've actually been asked; keep them generic, not personal.

### Adding or swapping an interviewer

To cover a new discipline, drop a new agent file in `.claude/agents/` modeled on an existing
`*-interviewer.md`, give it an axis to own, and add a row to the panel map. To retire one, remove
its agent and its row, and reassign its competencies so coverage stays complete.

---

## Automating the daily sweep

`/job-search-discover` is designed to run unattended. Schedule it so a fresh, ranked queue is
waiting each morning. It never touches Chrome, so it's safe to run headless.

### macOS (`launchd`)

Create `~/Library/LaunchAgents/com.example.source-jobs.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.example.source-jobs</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>-lc</string>
    <string>cd /path/to/agentic-job-search &amp;&amp; claude -p "/job-search-discover"</string>
  </array>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>6</integer><key>Minute</key><integer>0</integer></dict>
  <key>StandardOutPath</key><string>/tmp/source-jobs.log</string>
  <key>StandardErrorPath</key><string>/tmp/source-jobs.err</string>
</dict>
</plist>
```

Load it:

```bash
launchctl load ~/Library/LaunchAgents/com.example.source-jobs.plist
```

This runs `/job-search-discover` headless every day at 6:00am. Logs land in `/tmp/source-jobs.log`.

### Linux (`cron`)

```bash
crontab -e
```

Add a line to run it daily at 6:00am:

```cron
0 6 * * * cd /path/to/agentic-job-search && claude -p "/job-search-discover" >> /tmp/source-jobs.log 2>&1
```

Either way, replace `/path/to/agentic-job-search` with your clone's absolute path. Leave
`/job-search-pull` manual — it drives a logged-in Chrome and asks before it saves anything.

---

Still mapping the moving parts? → **[Architecture](ARCHITECTURE.md)**. Worried about your data?
→ **[Privacy](PRIVACY.md)**.
