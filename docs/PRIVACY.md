# Privacy

Your resume, work history, applications, and interview notes are some of the most sensitive
data you have. This system is built so that data never leaves your machine. This page is the
honest, complete account of how.

## Everything runs locally

There is no server, no database, no signup, no account, no telemetry. This is a
[Claude Code](https://claude.com/claude-code) **skill system** — Markdown procedures that run
on your computer and read and write plain-text files in your own folders. Nothing is uploaded
to a service operated by this project, because there is no such service.

The state *is* the files. When you run a command, Claude Code reads your files, does work, and
writes files back — on your machine.

## What stays on your machine

These two folders hold everything personal, and both live wherever you pointed them in
`config.json`:

| Folder | What's in it |
|---|---|
| `${WORKHISTORY_DIR}` | Your career evidence — resume bullet bank, positioning statements. **Read-only** to the system. |
| `${JOBSEARCH_DIR}` | Your search state — the ranked queue, application tracker, drafted resumes and cover letters, contact lists, interview prep, and your `priorities.md`. |

The most sensitive material the loop produces lives under `${JOBSEARCH_DIR}/interview-prep/`:
your mock-interview transcripts, the per-session turn-logs in `interview-prep/session-logs/`, the
`practice-log.md` of how you actually performed, and `interview-prep/outcome-calibration.md` (what
real interviews told you). These are raw and personal. They stay on your machine, and `.gitignore`
gives them extra coverage (below).

Your `config.json` (name, target role, folder paths, filters) also stays local.

## What `.gitignore` protects

The repo ships a `.gitignore` that keeps your private data out of git. It excludes:

```gitignore
config.json              # your name, paths, filters
job-search/              # all search state generated from your real search
work-history/            # your career evidence

# Mock-interview runtime artifacts — extra coverage for the sensitive stuff
**/session-logs/         # per-session turn-logs
**/*-transcript.md       # mock-interview transcripts
**/*-LIVE-transcript.md  # live-build round transcripts
```

The `job-search/` line already ignores `interview-prep/` and everything under it. The
`session-logs/` and `*-transcript.md` patterns are belt-and-suspenders: they protect those
artifacts even if you relocate your search data inside the repo.

It deliberately **keeps** `templates/**` — the example-filled blank files the repo ships with —
so the public template stays useful while your real data is ignored. Secrets patterns
(`.env`, `*.pem`) are excluded too, just in case.

**Verify it yourself.** From your clone:

```bash
git status --porcelain                       # your config.json and data folders should NOT appear
git check-ignore config.json                 # should print: config.json
git check-ignore job-search/interview-prep/session-logs/x-turnlog.md  # should print the path
```

If `config.json`, `job-search/`, `work-history/`, or any interview transcript ever shows up in
`git status`, stop and check your `.gitignore` before committing.

## The Chrome and Gmail integrations store no credentials

The LinkedIn pull (`/job-search-pull`) and Gmail job-alert mining (`/job-search-discover`) work
through Claude Code's **built-in integrations**, using sessions you're **already logged into**:

- **Chrome** — the system drives your existing logged-in LinkedIn tab. It does not ask for, see,
  or store your LinkedIn password.
- **Gmail** — the system reads job-alert digests through Claude Code's integration. It does not
  store your Google password or any token in the repo.

No API keys, passwords, OAuth tokens, or cookies are written into this repository or into
`config.json`. The `integrations` block in `config.json` is just two on/off switches —
`use_linkedin_chrome` and `use_gmail_alerts` — and nothing else.

Both integrations are **optional**. Turn either off in `config.json` and that half simply
doesn't run. The web/ATS discovery sweep works with neither.

## If you fork or share this repo

The repo you cloned is a public template — it contains only example data. To keep it that way:

- **Keep your real `${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` out of any public fork.** The
  `.gitignore` already does this if you leave the default `job-search/` and `work-history/`
  names, or if your folders live outside the repo entirely (recommended).
- **Never commit `config.json`** — it names you and your filters. It's gitignored; keep it that way.
- Before pushing anything public, do a quick scan for your own name, email, and home path:

  ```bash
  git grep -ni "your-name"            # should return nothing in tracked files
  git grep -nE "home/[a-z]+/"         # absolute home paths — should return nothing
  ```

- If you want to share *how* your search is going, share the output you choose — a snapshot, a
  summary — not the folders. The system never publishes anything on its own.

## The short version

Local files, local execution, no server. Your data folders and `config.json` are gitignored.
The integrations ride your existing logins and store no credentials in the repo. Nothing leaves
your machine unless you personally send it somewhere.

---

Back to the [README](../README.md) · how it works → [Architecture](ARCHITECTURE.md) · setting it
up → [Quickstart](QUICKSTART.md).
