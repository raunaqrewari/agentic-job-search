# Agentic Job Search

[![CI](https://github.com/raunaqrewari/agentic-job-search/actions/workflows/ci.yml/badge.svg)](https://github.com/raunaqrewari/agentic-job-search/actions/workflows/ci.yml)

**Your job search, run as one learnable loop — entirely on your own machine.**

It finds the right roles, ranks them by what you can actually win, writes materials good enough to stand out, tracks every application, and preps you for interviews — all from evidence that *builds itself* as you go. Runs on [Claude Code](https://claude.com/claude-code). No server, no signup, no data leaving your computer.

> Built by [Raunaq Rewari](https://raunaqrewari.pages.dev) for his own search, then generalized so anyone can clone it.

---

## The problem

A senior job search is a second full-time job, and every stage leaks effort:

- **Discovery is noise.** Roles are scattered across LinkedIn, job boards, alerts, and referrals — and most are wrong (wrong level, wrong discipline, wrong location). You burn hours reading JDs you'd never take.
- **Prioritization is gut-feel.** Thirty open tabs, and no honest answer to *"which three do I pursue today?"* You confuse *exciting* with *winnable*.
- **Tailoring is slow and blends in.** A genuinely tailored resume takes an hour, so you cut corners, send generic, and vanish into the ATS.
- **Warm paths go unused, threads go cold, prep gets reinvented** every single interview.
- **Worst: there's no feedback loop.** You can't tell if you're improving — so effort and outcome feel disconnected, and the whole thing grinds you down.

**The bet behind this tool:** treat the search as a *learnable system* — run from your own evidence, with a quality bar that won't let mediocre materials out the door, and a loop that gets sharper the more you use it.

---

## What it does — one loop

```
   discover ──▶ rank ──▶ tailor ──▶ track ──▶ prep ──▶ iterate
      ▲          (resume · cover · contacts · outreach,           │
      │           behind an un-skippable quality gate)            │
      └──────────────  your evidence bank (iterate backfills it) ◀┘
```

- **Discovers** roles across the web, ATS boards, and your job alerts — and drops the ones that fail your hard filters before you ever read them.
- **Ranks** the survivors by *can-I-win × do-I-want-it* against your demonstrated domains and target bands — not title-matching.
- **Tailors** a resume, cover letter, contacts list, and warm-intro outreach per role — every resume cleared by a **Judge** that blocks anything generic or unfounded.
- **Tracks** every application in one file and keeps your warm threads alive.
- **Preps** you per round, then lets you rehearse against **blind AI interviewers** calibrated to a senior bar.
- **Iterates:** every mock and real interview captures what you said and writes it back into your evidence — so your bank, your resume, and your ranking all get sharper over time.

---

## Why it's different

- **It ranks by whether you can *win*, not whether the title matches.** Tier is gated by the domains your work actually proves; your aspirations drive the daily shortlist, not false hope.
- **An un-skippable quality gate.** Every resume passes a Judge that scores six criteria — impact, JD-match, relevance, differentiation, honesty, scan — and **blocks generic or fabricated material** (it cross-checks every city, date, and metric against your real evidence, and flags gaps as `[NEED]` rather than inventing).
- **The evidence bank builds itself.** You don't write your life story up front. Drop in documents you already have (old resumes, performance reviews, brag docs) and it extracts them — or just *talk*: every mock interview captures what surfaced and files it into your bank. Onboarding is 10 minutes, not a weekend.
- **It's yours, and it's local.** Plain-text files on your machine. No server, no account, no telemetry. Your career data never leaves your computer.

---

## How the files connect

Everything is plain-text files on your machine. The **`work-history/` evidence bank** is the heart: you fill it once (drop in existing docs via `/job-search-intake`, or the 10-minute `seed.md`), the loop **reads** it to discover, rank, and tailor, and every mock interview **writes back** into it — the flywheel that makes your materials sharper over time.

![How the files connect — the work-history evidence bank at the center, fed by /job-search-intake and interview-capture, read by the discover → draft (behind the Judge) → track pipeline](docs/file-architecture.svg)

---

## Who it's for

Senior knowledge-workers running a serious search. The **discovery, ranking, tailoring, tracking, and the capture loop are discipline-agnostic** — they work from *your* criteria and *your* evidence, whatever your field. The **mock-interview panel ships tuned for product managers** today (a customizable competency map + swappable blind-interviewer agents), and is built to be adapted to your discipline — see [Customization](docs/CUSTOMIZATION.md).

---

## Get started

You need [Claude Code](https://claude.com/claude-code), a terminal, and macOS or Linux. (Optional: a logged-in Chrome + Gmail for the LinkedIn/alert integrations; `pandoc` + a PDF engine to render resumes to DOCX/PDF.)

**1. Clone and run setup** (~3 min — writes a gitignored `config.json`, scaffolds your folders):
```bash
git clone https://github.com/raunaqrewari/agentic-job-search.git
cd agentic-job-search
./setup.sh
```

**2. Give it your evidence** — two ways, do either or both:
- **Have old docs?** Drop previous resumes, performance reviews, or brag docs into `work-history/source-docs/`, then run `/job-search-intake` — it extracts your timeline, bullets, and contact facts into your bank.
- **Starting fresh?** Fill the 10-minute `work-history/seed.md` (career skeleton + 3–5 wins + one positioning sentence). The rest fills in as you go.

**3. Set your priorities** in `job-search/priorities.md` (`## Current focus`): discipline, seniority, location, the domains you can defend, the directions you want.

**4. Run the loop** in Claude Code:
```
/job-search-discover     # ranked queue of roles worth your time
/job-search-draft        # tailored resume + cover + outreach, behind the Judge
/job-search-track applied "Company / Role"   # after you apply
/mock-interview          # rehearse — and grow your evidence bank
```

Full step-by-step walkthrough → **[docs/QUICKSTART.md](docs/QUICKSTART.md)**.

---

## The commands

| Command | Stage | What it does |
|---|---|---|
| `/job-search-intake` | onboarding | Ingest existing docs → pre-build your evidence bank |
| `/job-search-discover` | discover + rank | Sweep (Gmail digests + web + ATS) → ranked queue + daily slate |
| `/job-search-pull` | discover + rank | Interactive LinkedIn pull + learning-signal update |
| `/job-search-draft` | tailor | Resume + cover + contacts + outreach, behind the Judge |
| `/job-search-track` | track | Record an application, advance status, sweep Gmail for updates |
| `/job-search-prep` | prep | Per-round interview prep docs |
| `/mock-interview` | prep + iterate | Rehearse vs. blind AI interviewers; capture writes results back to your bank |
| `/job-search-upskill` | iterate | Skill-gap heatmap across your target roles → a prioritized learning plan with resources |

---

## Privacy

Your resume, work history, applications, and interview notes are some of the most sensitive data you have. They **stay on your machine** — `config.json` and your data folders are gitignored, and nothing is ever uploaded. The Chrome/Gmail integrations ride your *existing* logins and store no credentials. The honest, complete account → **[docs/PRIVACY.md](docs/PRIVACY.md)**.

## What it is (and isn't)

A **Claude Code skill system** — Markdown "skill modules" that orchestrate Claude against plain-text files in your own folders. It is **not** a web app or a SaaS. There's no server, no signup, no sync. You run it locally; everything stays in your folders.

## Under the hood

- **[docs/PRD.md](docs/PRD.md)** — the product spec (the loop, the tracking model, what's deliberately *not* built).
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — how the pieces fit, including the capture flywheel and the resume Judge.
- **[docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md)** — tune the ranking, the discovery queries, and the interview panel for your discipline.
- **[dev/feedback-sim/](dev/feedback-sim/)** — how the loop is tested: a synthetic customer is driven through it end-to-end and scored. Build-in-the-open.

## License

MIT — see [LICENSE](LICENSE).
