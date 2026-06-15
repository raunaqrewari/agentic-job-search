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
copy_template() { # copy_template <src> <dest>
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" ]]; then
    dim "  skip (exists): $dest"
  else
    cp "$src" "$dest"
    echo "  + $dest"
  fi
}

echo
cyan "Scaffolding your folders from templates/…"
copy_template "$REPO_DIR/templates/job-search/priorities.example.md"             "$JS_EXPANDED/priorities.md"
copy_template "$REPO_DIR/templates/job-search/discovery.example.md"              "$JS_EXPANDED/discovery.md"
copy_template "$REPO_DIR/templates/work-history/resume-master.example.md"        "$WH_EXPANDED/resume-master.md"
copy_template "$REPO_DIR/templates/work-history/synthesis/positioning.example.md" "$WH_EXPANDED/synthesis/positioning.md"

echo
cyan "── Done. Next steps ──"
cat <<NEXT
  1. Fill in your career evidence:  $WH_EXPANDED/resume-master.md
                                    $WH_EXPANDED/synthesis/positioning.md
  2. Set your priorities/filters:   $JS_EXPANDED/priorities.md
  3. In Claude Code, run your first discovery:  /job-search-source   (or /job-search-pull)
  4. Then draft materials for a role:           /job-search-draft

  Full walkthrough → docs/QUICKSTART.md
NEXT
