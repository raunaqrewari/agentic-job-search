# Agentic Job Search

An agentic job-search **operating system** that runs on [Claude Code](https://claude.com/claude-code). It treats the search as something *learnable*: it discovers roles, ranks them against criteria you co-author, drafts tailored materials behind an un-skippable quality gate, keeps your warm threads from going cold, and runs a daily brief — all from plain-text files on your own machine.

> Built by [Raunaq Rewari](https://raunaqrewari.pages.dev) for his own search, then generalized so anyone can clone it. **Your data never leaves your computer.**

---

## What it does

```
 discover ──▶ rank ──▶ draft (resume · cover · contacts · outreach) ──▶ track ──▶ prep
    ▲                                                                              │
    └──────────────── learning loop (what you save / skip teaches it) ◀───────────┘
```

- **Discovers** roles two ways: a headless daily sweep (Gmail job alerts + web/ATS search) and an interactive LinkedIn pull.
- **Ranks** every role against *your* hard filters, demonstrated domains, and target bands — not title-matching.
- **Drafts** four artifacts per role from your own evidence, with a **Judge** that scores the resume on six criteria and blocks the hand-off until it passes.
- **Tracks** every application in one file; a morning brief flags what's stale, undrafted, or unprepped.
- **Learns** from which roles you save vs. skip, and adjusts.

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

Then, in Claude Code, run your first pull and draft. Full walkthrough → **[docs/QUICKSTART.md](docs/QUICKSTART.md)**.

## The commands

The product is one loop — **discover → rank → tailor → track → prep → iterate**:

| Command | Stage | What it does | Frequency |
|---|---|---|---|
| `/job-search-discover` | discover + rank | Sweep (Gmail digests + web + ATS) → ranked queue + daily apply slate | daily (automatable) |
| `/job-search-pull` | discover + rank | Interactive LinkedIn pull + learning-signal update | 2–3×/week |
| `/job-search-draft` | tailor | Draft resume + cover + contacts + outreach behind the Judge gate | on demand |
| `/job-search-track` | track | Record an application, advance status, sweep Gmail for updates | per application |
| `/job-search-prep` | prep | Per-round interview prep docs | before interviews |
| `/mock-interview` | prep + iterate | Practice vs. blind AI interviewers; capture writes results back to your bank | ongoing |

## How it fits together

You bring three things (the `setup.sh` scaffolds blank, example-filled versions):
1. **`work-history/`** — your career evidence: a resume bullet bank, positioning statements, a career timeline, behavioral `stories/`, per-era `chapters/`, and a peer-quote pool. The drafter and prep steps read these; they never edit them. (`setup.sh` scaffolds every file with an example-filled version; the bullet bank + positioning are the two to fill first.)
2. **`priorities.md`** — your hard filters, demonstrated domains, and target bands. You own "Current focus"; the agent maintains "Observed patterns."
3. **`discovery.md`** — the role-first query set the discovery sweep runs.

Architecture in depth → **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**. Customizing it → **[docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md)**.

## Privacy

Your resume, work history, applications, and interview notes are sensitive. They stay on your machine — `.gitignore` keeps them out of git, and the system never uploads them anywhere. Read the model → **[docs/PRIVACY.md](docs/PRIVACY.md)**.

## License

MIT — see [LICENSE](LICENSE).
