# Quickstart

Clone to first tailored resume in about 30 minutes. Every step has a copy-pasteable
command and a **✓ What good looks like** checkpoint so you know it worked before moving on.

You need [Claude Code](https://claude.com/claude-code), a terminal, and macOS or Linux.
A logged-in Chrome and Gmail unlock the discovery and pull integrations — **optional but
recommended** (see [Step 5](#5-optional-connect-chrome--gmail)).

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

## 2. Fill in your `work-history/` (about 10 min — the highest-leverage step)

This is your career evidence. The drafter reads it to write tailored resumes and never edits
it. The more honest, specific evidence you put here, the better every draft gets.

Open the scaffolded files in `${WORKHISTORY_DIR}` and replace the examples with your own:

- **Resume bullet bank** — every accomplishment you might ever put on a resume, written once.
  Lead with impact (numbers, adoption, hours saved). One bullet per line. Over-include; the
  drafter selects per role.
- **Positioning statements** — a handful of short paragraphs (the system labels them A–H),
  each framing you for a different kind of role. One might position you as a 0-to-1 builder,
  another as a senior domain expert. The drafter picks the one that fits each JD.

```bash
# open the folder in your editor (replace 'code' with your editor)
code "$(cat config.json | sed -n 's/.*"workhistory_dir": "\(.*\)".*/\1/p' | sed "s|~|$HOME|")"
```

**✓ What good looks like**

Your bullet bank has 20+ real bullets, each leading with a concrete outcome — not a
responsibility. You have at least two distinct positioning statements. No `<placeholder>`
or example text remains.

---

## 3. Set your `priorities.md` (about 5 min)

`priorities.md` (in `${JOBSEARCH_DIR}`) is how the system decides what's worth your time. It
**judges** roles; `discovery.md` finds them. Edit the **`## Current focus`** section — you own
it. Set:

- **Hard filters** — discipline, seniority, location, and anti-patterns. Anything that fails a
  hard filter is dropped before scoring. (These mirror `hard_filters` in `config.json`.)
- **Demonstrated domains** — the areas your work history actually proves. These **gate the
  tier**: a role in a domain you've shipped in lands in the top tier.
- **Ideal bands** — aspirational directions you're steering toward, each weighted 0–1. These
  drive **rank** and your daily slate, not the tier.

Leave **`## Observed patterns`**, **`## Anti-patterns`**, and **`## Feedback log`** alone — the
agent maintains those from your save/skip signals.

```bash
code "$(cat config.json | sed -n 's/.*"jobsearch_dir": "\(.*\)".*/\1/p' | sed "s|~|$HOME|")/priorities.md"
```

**✓ What good looks like**

`## Current focus` names your real discipline, seniority, and metro; lists 2–3 demonstrated
domains tied to actual experience; and 2–3 weighted ideal bands. The tier-gate logic now has
something true to match against.

---

## 4. Run your first discovery (about 5 min)

You have two ways to surface roles. Run either (or both) inside Claude Code, from the repo:

```bash
claude   # then, at the prompt:
```

```
/job-search-source
```

`/job-search-source` is the headless sweep: it runs the queries in `discovery.md` across the
web and ATS boards (Greenhouse, Ashby, Lever, Workable, SmartRecruiters, Workday) and, if Gmail
is connected, mines your job-alert digests. It writes ranked roles into `queue.md`.

Or, for an interactive LinkedIn pull (needs Chrome — see Step 5):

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

## 5. (Optional) Connect Chrome + Gmail

These unlock the LinkedIn pull and Gmail job-alert mining. They use your **already-logged-in**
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
  `/job-search-source` mines those digests.

Everything except these two integrations works fully offline. Skip this step and the web/ATS
half of discovery still runs.

> **Rendering to DOCX/PDF.** `/job-search-draft` renders each resume to DOCX + PDF via
> `${JOBSEARCH_DIR}/_tools/render-resume.sh`, which needs **pandoc** and a **PDF engine**
> (`weasyprint`, `wkhtmltopdf`, or a LaTeX engine). Install them once:
> `brew install pandoc weasyprint` (macOS) or `sudo apt-get install pandoc && pip install weasyprint`
> (Linux). Without a PDF engine the DOCX still renders; only the page-count gate is skipped.

**✓ What good looks like**

`/job-search-pull` opens your LinkedIn without asking you to log in, and `/job-search-source`
reports it found job-alert emails.

---

## 6. Draft on your first role (about 5 min)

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

It also adds a row to `applications/tracker.md` in the same turn.

**✓ What good looks like**

You have four files for the role under `${JOBSEARCH_DIR}`, the per-role report shows a Judge
scorecard that **passed**, and `tracker.md` has a new row at status `drafting`. The resume
leads with impact and reads like *you*, not a generic template.

---

## You're running

From here the rhythm is:

| When | Run | Why |
|---|---|---|
| Daily | `/job-search-source` | fresh roles into the queue (automatable — see [Customization](CUSTOMIZATION.md#automating-the-daily-sweep)) |
| 2–3×/week | `/job-search-pull` | LinkedIn pull + teach the ranker |
| On demand | `/job-search-draft` | tailored materials for a role |
| Weekly | `/job-search-inbound` | mine recruiter emails / DMs → draft replies |
| Before interviews | `/job-search-prep` | per-round prep docs |

Want to change how it ranks, discovers, or automates? → **[Customization](CUSTOMIZATION.md)**.
Wondering what stays on your machine? → **[Privacy](PRIVACY.md)**.
How it all fits together → **[Architecture](ARCHITECTURE.md)**.
