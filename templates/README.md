# Templates

These are **starting templates** that `setup.sh` copies into your own folders so a new search begins with blank-but-illustrative files instead of an empty directory.

On setup, the `.example.md` suffix is dropped and each file lands in the configured path:

| Template | Copied to | What it is |
|---|---|---|
| `job-search/priorities.example.md` | `${JOBSEARCH_DIR}/priorities.md` | The tier + 0–100 rank scoring rules. Reusable framework; you fill in your focus, domains, and filters. |
| `job-search/discovery.example.md` | `${JOBSEARCH_DIR}/discovery.md` | The role-first query set + ATS liveness-check list. You swap in your titles and differentiator keywords. |
| `work-history/resume-master.example.md` | `${WORKHISTORY_DIR}/resume-master.md` | The bullet-bank structure + summary formula + selection algorithm. You paste in your own bullets. |
| `work-history/synthesis/positioning.example.md` | `${WORKHISTORY_DIR}/synthesis/positioning.md` | Blank positioning statements A–I. You write one per domain you can credibly claim. |

**How to use them:** after `setup.sh` runs, open each copied file and replace every `<placeholder>` and `EXAMPLE:` line with your own data. The *framework* (scoring logic, the selection algorithm, the A–I letter scheme) is domain-agnostic — keep it. Only the **content** is yours to fill.

`${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` are read from your `config.json` (see `config.example.json` in the repo root). Nothing here contains anyone's real data — every example is for a fictional generic Product Manager.
