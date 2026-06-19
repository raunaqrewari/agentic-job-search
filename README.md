# Agentic Job Search

An agentic job-search **operating system** that runs on [Claude Code](https://claude.com/claude-code). It treats the search as something *learnable*: one loop that discovers roles, ranks them against criteria you co-author, drafts tailored materials behind an un-skippable quality gate, tracks every application, and preps you per round — all from plain-text files on your own machine. And it **builds its own evidence**: you start with a 10-minute seed, and every practice interview writes what you said back into your bank.

> Built by [Raunaq Rewari](https://raunaqrewari.pages.dev) for his own search, then generalized so anyone can clone it. **Your data never leaves your computer.**

---

## What it does

One loop — a flywheel, because **iterate feeds captured evidence back** into the bank that powers discover, rank, and tailor:

```
   discover ──▶ rank ──▶ tailor ──▶ track ──▶ prep ──▶ iterate
      ▲          (resume · cover · contacts · outreach,           │
      │           behind the Judge gate)                          │
      └──────────── evidence bank (the iterate stage backfills) ◀─┘
```

- **Discovers** roles via a sweep (Gmail job-alert digests + web/ATS search) and an interactive LinkedIn pull, dropping the ones that fail a hard filter.
- **Ranks** every survivor by *can-I-win* × *do-I-want-it* against your hard filters, demonstrated domains, and target bands — not title-matching.
- **Tailors** four artifacts per role from your own evidence, with a **Judge** that scores the resume on six criteria and blocks the hand-off until it passes.
- **Tracks** every application in one file, advancing status from applied through offer.
- **Preps** you per round, including practice against blind AI interviewers.
- **Iterates** — every mock and real-interview debrief captures what surfaced and writes it back into your bank, so your evidence, resume, and ranking get sharper over time.

**You don't fill in everything up front.** You write a 10-minute seed; the loop builds the rest.

## What it is (and isn't)

This is a **Claude Code skill system** — Markdown "skill modules" that orchestrate Claude against files on your machine. It is **not** a web app or a SaaS. There's no server, no signup, no data sync. You run it locally; everything stays in your folders.

## Requirements

- [Claude Code](https://claude.com/claude-code)
- A logged-in Chrome (for the LinkedIn pull) and Gmail (for job-alert digests) — both via Claude Code's built-in integrations. *Optional but recommended.*
- macOS or Linux. (The optional daily automation uses `launchd` on macOS / `cron` on Linux.)

## Quick start

```bash
git clone https://github.com/raunaqrewari/agentic-job-search.git
cd agentic-job-search
./setup.sh        # interactive: writes config.json + scaffolds your folders from templates/
```

Then, in Claude Code, fill the 10-minute seed and run your first discover and draft. Full walkthrough → **[docs/QUICKSTART.md](docs/QUICKSTART.md)**.

## The commands

The product is one loop — **discover → rank → tailor → track → prep → iterate**:

| Command | Stage | What it does | Frequency |
|---|---|---|---|
| `/job-search-intake` | onboarding | Ingest existing docs (old resumes, perf reviews, brag docs) → pre-build your evidence bank | once, at start |
| `/job-search-discover` | discover + rank | Sweep (Gmail digests + web + ATS) → ranked queue + daily apply slate | daily (automatable) |
| `/job-search-pull` | discover + rank | Interactive LinkedIn pull + learning-signal update | 2–3×/week |
| `/job-search-draft` | tailor | Draft resume + cover + contacts + outreach behind the Judge gate | on demand |
| `/job-search-track` | track | Record an application, advance status, sweep Gmail for updates | per application |
| `/job-search-prep` | prep | Per-round interview prep docs | before interviews |
| `/mock-interview` | prep + iterate | Practice vs. blind AI interviewers; capture writes results back to your bank | ongoing |

## How it fits together

You start with two short things (the `setup.sh` scaffolds blank, example-filled versions):

1. **`work-history/seed.md`** — your 10-minute seed: career skeleton (companies/titles/dates), 3–5 raw one-line wins, and one positioning sentence. That's it. The rest of `work-history/` — the full resume bullet bank (`resume-master.md`), behavioral `stories/`, per-era `chapters/`, and the `positioning.md` statements — starts as scaffolded examples and **fills itself in as you go**: every `/mock-interview` and `/job-search-debrief` captures what you said and writes it back. The coverage table in `stories/README.md` is your progress bar.
2. **`priorities.md`** — your hard filters, demonstrated domains, and target bands. You own "Current focus"; the agent maintains "Observed patterns." This is what discovery ranks against.

`discovery.md` — the role-first query set the sweep runs — is scaffolded for you and tunable later.

The first draft is intentionally rough: with a thin bank, the Judge flags `[NEED: …]` gaps honestly instead of fabricating. The loop is what makes it good.

Architecture in depth → **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**. The full product spec → **[docs/PRD.md](docs/PRD.md)**. Customizing it → **[docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md)**.

## Privacy

Your resume, work history, applications, and interview notes are sensitive. They stay on your machine — `.gitignore` keeps them out of git, and the system never uploads them anywhere. Read the model → **[docs/PRIVACY.md](docs/PRIVACY.md)**.

## License

MIT — see [LICENSE](LICENSE).
