#!/usr/bin/env bash
# Interactive setup for agentic-job-search.
# Writes config.json and scaffolds your two data folders from templates/.
# Re-running is safe: it never overwrites existing config or data without asking.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cyan() { printf "\033[36m%s\033[0m\n" "$1"; }
dim()  { printf "\033[2m%s\033[0m\n" "$1"; }

cyan "── agentic-job-search setup ──"
echo
dim "Your data stays on this machine. config.json and your folders are gitignored."
echo

# ── Guard against clobbering an existing config ──────────────────────────────
if [[ -f "$REPO_DIR/config.json" ]]; then
  read -r -p "config.json already exists. Overwrite it? [y/N] " ans
  [[ "${ans:-N}" =~ ^[Yy]$ ]] || { echo "Keeping existing config. Nothing changed."; exit 0; }
fi

# ── Prompt with defaults ─────────────────────────────────────────────────────
ask() { # ask "Prompt" "default" -> echoes the answer
  local prompt="$1" def="$2" reply
  read -r -p "$prompt [$def]: " reply
  echo "${reply:-$def}"
}

NAME="$(ask "Your name" "Your Name")"
EMAIL="$(ask "Your email (for resume + cover letterhead)" "you@email.com")"
LINKEDIN="$(ask "Your LinkedIn handle (the part after linkedin.com/in/)" "your-handle")"
ROLE="$(ask "Target role" "Product Manager")"
JOBSEARCH_DIR="$(ask "Job-search state folder" "$HOME/job-search-os/job-search")"
WORKHISTORY_DIR="$(ask "Career-evidence folder" "$HOME/job-search-os/work-history")"

# Expand a leading ~ for the paths we actually create.
JS_EXPANDED="${JOBSEARCH_DIR/#\~/$HOME}"
WH_EXPANDED="${WORKHISTORY_DIR/#\~/$HOME}"

# ── Write config.json ────────────────────────────────────────────────────────
cat > "$REPO_DIR/config.json" <<JSON
{
  "name": "$NAME",
  "email": "$EMAIL",
  "linkedin": "$LINKEDIN",
  "target_role": "$ROLE",
  "paths": {
    "jobsearch_dir": "$JOBSEARCH_DIR",
    "workhistory_dir": "$WORKHISTORY_DIR"
  },
  "hard_filters": {
    "discipline": "$ROLE",
    "exclude_disciplines": [],
    "seniority": "Senior+",
    "location": "US-based; Remote-US or <your metro>",
    "anti_patterns": []
  },
  "demonstrated_domains": ["D1: <a domain your work proves>"],
  "ideal_bands": [{ "name": "<an aspirational direction>", "weight": 1.0 }],
  "integrations": { "use_linkedin_chrome": true, "use_gmail_alerts": true }
}
JSON
cyan "✓ Wrote config.json"

# ── Scaffold folders from templates (never overwrite existing files) ─────────
copy_template() { # copy_template <src> <dest> [chmod-flag]
  local src="$1" dest="$2" mode="${3:-}"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" ]]; then
    dim "  skip (exists): $dest"
  else
    cp "$src" "$dest"
    [[ "$mode" == "+x" ]] && chmod +x "$dest"
    echo "  + $dest"
  fi
}

echo
cyan "Scaffolding your folders from templates/…"

# --- Job-search state ---
copy_template "$REPO_DIR/templates/job-search/priorities.example.md"  "$JS_EXPANDED/priorities.md"
copy_template "$REPO_DIR/templates/job-search/discovery.example.md"   "$JS_EXPANDED/discovery.md"
copy_template "$REPO_DIR/templates/job-search/_tools/render-resume.sh" "$JS_EXPANDED/_tools/render-resume.sh" "+x"
copy_template "$REPO_DIR/templates/job-search/_tools/render-cover.sh"  "$JS_EXPANDED/_tools/render-cover.sh"  "+x"
copy_template "$REPO_DIR/templates/job-search/interview-prep/frameworks-and-questions.example.md" "$JS_EXPANDED/interview-prep/frameworks-and-questions.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/essentials.example.md"               "$JS_EXPANDED/interview-prep/essentials.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/practice-log.example.md"             "$JS_EXPANDED/interview-prep/practice-log.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/curriculum.example.md"               "$JS_EXPANDED/interview-prep/curriculum.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/talking-points.example.md"           "$JS_EXPANDED/interview-prep/talking-points.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/competency-map.example.md"           "$JS_EXPANDED/interview-prep/competency-map.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-panel.example.md"     "$JS_EXPANDED/interview-prep/mock-interview-panel.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-rubrics.example.md"   "$JS_EXPANDED/interview-prep/mock-interview-rubrics.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-bank-axis1-product-sense.example.md" "$JS_EXPANDED/interview-prep/mock-interview-bank-axis1-product-sense.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-bank-axis1-analytics.example.md"     "$JS_EXPANDED/interview-prep/mock-interview-bank-axis1-analytics.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-bank-axis2.example.md"               "$JS_EXPANDED/interview-prep/mock-interview-bank-axis2.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/mock-interview-bank-axis3.example.md"               "$JS_EXPANDED/interview-prep/mock-interview-bank-axis3.md"
copy_template "$REPO_DIR/templates/job-search/interview-prep/outcome-calibration.example.md"      "$JS_EXPANDED/interview-prep/outcome-calibration.md"

# --- Career evidence (read-only source for drafts) ---
# seed.md is the 10-min start; source-docs/ is the doc-ingest on-ramp; the rest of
# the bank fills in via /job-search-intake and the mock/capture loop.
copy_template "$REPO_DIR/templates/work-history/seed.example.md"                  "$WH_EXPANDED/seed.md"
copy_template "$REPO_DIR/templates/work-history/source-docs/README.example.md"    "$WH_EXPANDED/source-docs/README.md"
copy_template "$REPO_DIR/templates/work-history/README.example.md"                "$WH_EXPANDED/README.md"
copy_template "$REPO_DIR/templates/work-history/resume-master.example.md"         "$WH_EXPANDED/resume-master.md"
copy_template "$REPO_DIR/templates/work-history/career-timeline.example.md"       "$WH_EXPANDED/career-timeline.md"
copy_template "$REPO_DIR/templates/work-history/synthesis/positioning.example.md" "$WH_EXPANDED/synthesis/positioning.md"
copy_template "$REPO_DIR/templates/work-history/synthesis/peer-quotes.example.md" "$WH_EXPANDED/synthesis/peer-quotes.md"
copy_template "$REPO_DIR/templates/work-history/stories/README.example.md"        "$WH_EXPANDED/stories/README.md"
copy_template "$REPO_DIR/templates/work-history/stories/01-example-story.example.md" "$WH_EXPANDED/stories/01-example-story.md"
copy_template "$REPO_DIR/templates/work-history/chapters/2024-example-chapter.example.md" "$WH_EXPANDED/chapters/2024-example-chapter.md"

# --- Empty working files the modules append to (create only if absent) ───────
seed_empty() { # seed_empty <dest> <heading>
  local dest="$1" heading="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" ]]; then dim "  skip (exists): $dest"; else printf '%s\n' "$heading" > "$dest"; echo "  + $dest"; fi
}
seed_empty "$JS_EXPANDED/queue.md"                 "# Queue"
seed_empty "$JS_EXPANDED/saved-jobs-raw.md"        "# Saved-jobs raw log"
seed_empty "$JS_EXPANDED/todos.md"                 "# Todos"
seed_empty "$JS_EXPANDED/applications/tracker.md"  "# Application Tracker"
seed_empty "$JS_EXPANDED/networking/warm-intros.md" "# Warm intros"

# --- Letterhead for cover letters (generated from your config) ───────────────
LH="$JS_EXPANDED/_tools/letterhead.md"
if [[ -e "$LH" ]]; then
  dim "  skip (exists): $LH"
else
  cat > "$LH" <<LETTERHEAD
**$NAME**
$EMAIL | linkedin.com/in/$LINKEDIN
LETTERHEAD
  echo "  + $LH"
fi

echo
cyan "── Done. Next steps ──"
cat <<NEXT
  1. Fill the 10-min seed (that's all you need to start):  $WH_EXPANDED/seed.md
  2. Set your priorities/filters:                          $JS_EXPANDED/priorities.md
  3. (For DOCX/PDF output) install:  pandoc + a PDF engine (weasyprint or basictex)
  4. In Claude Code, run your first discovery:  /job-search-discover   (or /job-search-pull)
  5. Draft materials for a role:                /job-search-draft
  6. Then grow your bank by practicing:         /mock-interview

  The rest of work-history/ fills in as you go — every mock + real interview captures
  what you say and writes it back. Full walkthrough → docs/QUICKSTART.md
NEXT
