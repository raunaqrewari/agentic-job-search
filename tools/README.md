# tools/

Small, deterministic helpers the skill modules shell out to. No LLM, no state.

## `ats-search.py` — deterministic ATS job-board client
Queries public job-board JSON APIs (Greenhouse, Ashby, Lever) so discovery gets
**live postings from the source of truth** instead of scraping HTML (which rots —
a closed role can render thin-but-not-error and get mis-scored). Stdlib only; no
`pip install`.

```bash
# list open roles on a board
python3 tools/ats-search.py search greenhouse <slug>
python3 tools/ats-search.py search ashby <slug> --query "product manager" --limit 15
python3 tools/ats-search.py search lever <slug>

# is a specific posting still live?
python3 tools/ats-search.py liveness greenhouse <slug> <job-id>
```
Output is normalized JSON: `{ats, id, title, location, department, url, updated}`.
Board-not-found → empty result (exit 0, note on stderr); network/transport errors
exit non-zero. Used by `/job-search-discover` Steps 4 and 6.

Finding a board slug: it's the path segment in the apply URL, e.g.
`job-boards.greenhouse.io/<slug>`, `jobs.ashbyhq.com/<slug>`, `jobs.lever.co/<slug>`.

### Add a job board (the `/add-portal` pattern)
1. Add the board's list endpoint to `BOARD_URL` (a `{slug}` template).
2. Write a `parse_<ats>(data) -> list` that maps its JSON to the common schema
   via `_rec(...)` (keep it a **pure function** — no I/O — so it's testable).
3. Register it in `DISPATCH`.
4. Add a fixture + assertions in `tests/test_ats_search.py` (no live network in
   tests — feed the parser a representative JSON sample).

Live smoke tests are **not** in CI (they hit real portals — network-flaky, and
some boards' ToS forbid automated requests). CI runs the parse tests + a compile
check; live testing stays a local, on-demand step (`python3 tools/ats-search.py search …`).

## `lint.sh` — repo health checks
Command/module reference integrity, no dangling/renamed refs, setup.sh template
paths, shell/JSON validity, frontmatter, and a PII/secrets scan. Run by CI and
locally: `bash tools/lint.sh`.
