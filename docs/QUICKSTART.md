# Quickstart

Clone to your first tailored resume in about 30 minutes. Every step has a copy-pasteable
command and a **✓ What good looks like** checkpoint so you know it worked before moving on.

The big idea: **you don't fill in your whole career up front.** You write a 10-minute *seed*,
and the loop builds the rest. Every mock interview and real-interview debrief captures what you
said and writes it back into your evidence bank — so your bank, resume, and ranking get sharper
as you go. The first draft is intentionally rough; that's the point.

For the full product spec — scope, the tracking model, what's deliberately *not* built — see
**[docs/PRD.md](PRD.md)**. This page is the hands-on path.

You need [Claude Code](https://claude.com/claude-code), a terminal, and macOS or Linux.
A logged-in Chrome and Gmail unlock the discovery and pull integrations — **optional but
recommended** (see [Step 4](#4-optional-connect-chrome--gmail)).

Throughout, `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` are the two folders the system
reads and writes. `setup.sh` decides where they live and records the paths in `config.json`.

---

## 1. Clone and run setup (about 3 min)

```bash
git clone https://github.com/raunaqrewari/agentic-job-search.git
cd agentic-job-search
./setup.sh
```

`setup.sh` is interactive. It asks for your name, target role, and where to put your two
data folders, then:

- writes `config.json` (your private copy of `config.example.json` — gitignored, never committed)
- scaffolds `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` from `templates/` with example-filled,
  blank-for-you files

**✓ What good looks like**

```bash
cat config.json | grep -A3 '"paths"'   # shows your jobsearch_dir + workhistory_dir
ls "$(cat config.json | sed -n 's/.*"jobsearch_dir": "\(.*\)".*/\1/p' | sed "s|~|$HOME|")"
```

You should see `config.json` in the repo and your two folders scaffolded with files like
`priorities.md`, `discovery.md`, and an empty `applications/tracker.md`. If `setup.sh`
asked no questions or wrote nothing, re-run it from the repo root.

---

## 2. Fill the seed (about 10 min — not your whole history)

This is the only writing you do before the loop starts. Open `seed.md` in `${WORKHISTORY_DIR}`
and fill four things:

- **Career skeleton** — companies, titles, dates. Just the spine.
- **3–5 raw wins** — one line each, the things you'd say out loud if someone asked what you're
  proud of. Don't polish. Lead with the outcome.
- **One positioning sentence** — "I'm a `<role>` who `<the one thing that makes you different>`."
  This becomes positioning statement **A**.
- **Priorities** — in `${JOBSEARCH_DIR}/priorities.md` under **`## Current focus`**: your
  discipline, seniority, metro, 2–3 demonstrated domains, and 2–3 ideal bands. This is what
  discovery ranks against.

```bash
# open the seed and priorities in your editor (replace 'code' with your editor)
JOBSEARCH=$(cat config.json | sed -n 's/.*"jobsearch_dir": "\(.*\)".*/\1/p' | sed "s|~|$HOME|")
WORKHIST=$(cat config.json | sed -n 's/.*"workhistory_dir": "\(.*\)".*/\1/p' | sed "s|~|$HOME|")
code "$WORKHIST/seed.md" "$JOBSEARCH/priorities.md"
```

The rest of `work-history/` — the full `resume-master.md` bullet bank, `stories/`, `chapters/`,
the `positioning.md` A–I statements — starts as scaffolded examples and **fills in as you go**
(Step 6). Don't fill them now.

> **Faster on-ramp — recommended if you have them.** Drop documents you already have (old
> resumes, performance reviews, brag docs, a LinkedIn export) into `${WORKHISTORY_DIR}/source-docs/`
> and run **`/job-search-intake`**. It extracts the real evidence — your timeline, resume bullets,
> chapters, your real name/city/email, even stories from reviews — into your bank, so your *first*
> draft (Step 5) is backed by real material instead of placeholders. It only extracts what's in the
> docs (gaps become `[NEED]`), never fabricates, and your docs stay local + gitignored. The seed is
> the minimum; intake is the accelerator — do either or both.

**✓ What good looks like**

`seed.md` has your real career skeleton, 3–5 honest one-line wins, and one positioning sentence.
`priorities.md`'s `## Current focus` names your real discipline, seniority, and metro, with 2–3
demonstrated domains tied to actual experience. No `<EXAMPLE: …>` placeholder text remains in
either. Leave `## Observed patterns`, `## Anti-patterns`, and `## Feedback log` alone — the agent
maintains those.

---

## 3. Discover and rank (about 5 min)

Open Claude Code from the repo and run discover:

```bash
claude   # then, at the prompt:
```

```
/job-search-discover
```

`/job-search-discover` runs the queries in `discovery.md` across the web and ATS boards
(Greenhouse, Ashby, Lever, Workable, SmartRecruiters, Workday), and — if Gmail is connected —
folds in your job-alert digests. It drops roles that fail a hard filter, scores the survivors
by *can-I-win* (tier) × *do-I-want-it* (0–100) against `priorities.md`, and writes a ranked
list to `queue.md`. **It needs only the seed** — no full work history required.

For an interactive LinkedIn pull instead (needs Chrome — see Step 4):

```
/job-search-pull
```

`/job-search-pull` reads your LinkedIn Saved Jobs, learns from what changed since last time,
searches against `priorities.md`, and proposes top picks (it asks before saving anything back,
capped at 5).

**✓ What good looks like**

`${JOBSEARCH_DIR}/queue.md` now holds a ranked list of roles, each with a tier and a short
reason tied to your domains and bands. If the queue is empty, widen the queries in
`discovery.md` (see [Customization](CUSTOMIZATION.md#discovery-queries)) and re-run.

---

## 4. (Optional) Connect Chrome + Gmail

These unlock the LinkedIn pull and Gmail job-alert digests. They use your **already-logged-in**
sessions through Claude Code's built-in integrations — **no passwords or tokens are stored in
the repo** (see [Privacy](PRIVACY.md)).

- **Chrome** — sign in to LinkedIn in Chrome as you normally would. `/job-search-pull` and the
  contact-discovery step of `/job-search-draft` attach to that logged-in tab over the Chrome
  DevTools Protocol, so Chrome must be launched with remote debugging enabled:

  ```bash
  # macOS — quit Chrome first, then:
  /Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --remote-debugging-port=9222
  ```

  If you skip this, run those commands with `--no-chrome` and they fall back to local data.
- **Gmail** — make sure your job-alert emails land in the Gmail account Claude Code can read.
  `/job-search-discover` folds those digests into the sweep; `/job-search-track sweep` uses Gmail
  to confirm status changes.

Everything except these two integrations works fully offline. Skip this step and the web/ATS
half of discovery still runs.

> **Rendering to DOCX/PDF.** `/job-search-draft` renders each resume to DOCX + PDF via
> `${JOBSEARCH_DIR}/_tools/render-resume.sh`, which needs **pandoc** and a **PDF engine**
> (`weasyprint`, `wkhtmltopdf`, or a LaTeX engine). Install them once:
> `brew install pandoc weasyprint` (macOS) or `sudo apt-get install pandoc && pip install weasyprint`
> (Linux). Without a PDF engine the DOCX still renders; only the page-count gate is skipped.

**✓ What good looks like**

`/job-search-pull` opens your LinkedIn without asking you to log in, and `/job-search-discover`
reports it found job-alert emails.

---

## 5. Draft on your first role (about 5 min)

Pick a role from `queue.md` and run:

```
/job-search-draft
```

By default it drafts your top picks. For each role it produces four artifacts from your own
evidence — and routes the resume through the **Judge**, an un-skippable quality gate that
scores it on six criteria (impact, JD-match, relevance, differentiation, honesty, scan) and
blocks the hand-off until it passes:

1. `resume/<slug>.md`
2. `cover-letters/<slug>.md`
3. `networking/contacts-<slug>.md`
4. `networking/outreach-<slug>.md`

It marks the role's row in `queue.md` `✎ DRAFTED {date}`. The role **stays in the queue** — no
tracker row is created yet. (The tracker row gets created later, when you actually apply.)

**Expect this first one to be rough.** With only a seed in the bank, the Judge can't fabricate
what isn't there — instead of inventing detail, it flags gaps honestly as `[NEED: …]`. That's
the system working as designed. Step 6 is how those gaps get filled.

**✓ What good looks like**

You have four files for the role under `${JOBSEARCH_DIR}`, the per-role report shows a Judge
scorecard that **passed**, and the role's row in `queue.md` now reads `✎ DRAFTED`. The resume
leads with impact and reads like *you* — with a few honest `[NEED: …]` flags where your bank is
still thin.

---

## 6. Record the application and grow your bank

When you actually apply, move the role into the tracker:

```
/job-search-track applied "Company / Role"
```

This creates the 9-column tracker row in `applications/tracker.md` and clears the role from
`queue.md`. Later, `/job-search-track screen|onsite|offer|rejected "Company / Role"` advances
the status, and `/job-search-track sweep` can scan Gmail for updates.

Then comes the step that makes everything better — practice:

```
/mock-interview
```

`/mock-interview` spawns a **blind** AI interviewer (it can't see your prep files, so its
questions stay honest), asks you questions, and coaches your answers. When the session closes,
`interview-capture` takes what surfaced and writes it back through your bank:
chapters → stories → the coverage table → resume bullets → talking points → positioning.

This is the flywheel. Each mock and each real-interview `/job-search-debrief` makes your
evidence richer and more defensible — because every entry came from being interviewed on it.
After ~5–8 sessions your bank is richer than you'd ever write by hand.

**✓ What good looks like**

After your first mock, **a new `stories/NN-*.md` file appeared** in `${WORKHISTORY_DIR}`, and **a
coverage row in `stories/README.md` flipped** to reflect it. That's the bank building itself.
Run `/job-search-draft` again on a fresh role and the `[NEED: …]` flags start disappearing.

---

## You're running

The loop is **discover → rank → tailor → track → prep → iterate**, and iterate feeds back into
the bank that powers discover/rank/tailor. The rhythm:

| When | Run | Why |
|---|---|---|
| Daily | `/job-search-discover` | fresh ranked roles into the queue (automatable — see [Customization](CUSTOMIZATION.md#automating-the-daily-sweep)) |
| 2–3×/week | `/job-search-pull` | LinkedIn pull + teach the ranker |
| On demand | `/job-search-draft` | tailored materials for a role (marks `✎ DRAFTED`) |
| When you apply | `/job-search-track applied "…"` | create the tracker row; advance status as you go |
| Ongoing | `/mock-interview` | practice + grow your bank (the flywheel) |
| Before interviews | `/job-search-prep` | per-round prep docs |
| After a real interview | `/job-search-debrief` | capture what surfaced back into the bank |

Want to change how it ranks, discovers, or automates? → **[Customization](CUSTOMIZATION.md)**.
Wondering what stays on your machine? → **[Privacy](PRIVACY.md)**.
How it all fits together → **[Architecture](ARCHITECTURE.md)**. The full spec → **[PRD](PRD.md)**.
