# Templates

These are **starting templates** that `setup.sh` copies into your own folders so a new search begins with blank-but-illustrative files instead of an empty directory.

On setup, the `.example.md` suffix is dropped and each file lands in the configured path:

**Job-search state** (`${JOBSEARCH_DIR}`):

| Template | Copied to | What it is |
|---|---|---|
| `job-search/priorities.example.md` | `priorities.md` | The tier + 0–100 rank scoring rules. Reusable framework; you fill in your focus, domains, and filters. |
| `job-search/discovery.example.md` | `discovery.md` | The role-first query set + ATS liveness-check list. You swap in your titles and differentiator keywords. |
| `job-search/field-notes.example.md` | `field-notes.md` | The reflection-journal + the canonical trigger procedure every module's final step invokes. |
| `job-search/_tools/render-resume.sh` | `_tools/render-resume.sh` | Renders a resume markdown to DOCX + PDF and prints the page-count gate. (Installed executable.) |
| `job-search/_tools/render-cover.sh` | `_tools/render-cover.sh` | Renders a cover letter to a letterheaded PDF. (Installed executable.) |
| `job-search/interview-prep/*.example.md` | `interview-prep/*.md` | Reference scaffolds (frameworks, essentials, practice log, curriculum, talking points) the prep doc links to. |

**Career evidence** (`${WORKHISTORY_DIR}`, read-only to the system):

| Template | Copied to | What it is |
|---|---|---|
| `work-history/README.example.md` | `README.md` | The data-flow contract: what each work-history file is and how the steps consume it. |
| `work-history/resume-master.example.md` | `resume-master.md` | The bullet-bank structure + summary formula + selection algorithm. You paste in your own bullets. |
| `work-history/career-timeline.example.md` | `career-timeline.md` | Chronological roles/companies/dates — for timeline contiguity + ex-coworker matching. |
| `work-history/synthesis/positioning.example.md` | `synthesis/positioning.md` | Blank positioning statements A–I. You write one per domain you can credibly claim. |
| `work-history/synthesis/peer-quotes.example.md` | `synthesis/peer-quotes.md` | Peer/manager quote pool — for reference asks + interview prep only, never rendered into materials. |
| `work-history/stories/README.example.md` | `stories/README.md` | The canonical STAR-story → competency coverage map. |
| `work-history/stories/01-example-story.example.md` | `stories/01-example-story.md` | A sample STAR behavioral story in the format you copy. |
| `work-history/chapters/2024-example-chapter.example.md` | `chapters/2024-example-chapter.md` | A sample per-era "career chapter" — the deep-detail layer beneath the bullet bank. |

`setup.sh` also seeds empty working files the modules append to (`queue.md`, `applications/tracker.md`, `networking/warm-intros.md`, `inbound.md`, `saved-jobs-raw.md`, `todos.md`) and a `_tools/letterhead.md` built from your `config.json`.

**How to use them:** after `setup.sh` runs, open each copied file and replace every `<placeholder>` and `EXAMPLE:` line with your own data. The *framework* (scoring logic, the selection algorithm, the A–I letter scheme) is domain-agnostic — keep it. Only the **content** is yours to fill.

`${JOBSEARCH_DIR}` and `${WORKHISTORY_DIR}` are read from your `config.json` (see `config.example.json` in the repo root). Nothing here contains anyone's real data — every example is for a fictional generic Product Manager.
