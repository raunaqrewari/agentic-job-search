#!/usr/bin/env bash
# render-cover.sh — render a cover-letter Markdown to a letterheaded PDF.
#
# Usage:  render-cover.sh path/to/<company-slug>-<role-slug>.md
# Output: <same-dir>/<slug>.pdf   (the ONLY kept artifact — caller deletes the .md)
#
# What it does (per job-search-draft.md §3c):
#   - Prepends a letterhead (name + email + LinkedIn — NO phone).
#   - Strips the leading `# Cover Letter …` H1 and any `<!-- … -->` HTML-comment metadata.
#   - Renders to PDF.
#
# Letterhead source (first found wins):
#   1. $LETTERHEAD env var (path to a markdown snippet)
#   2. <this-tools-dir>/letterhead.md   (written by setup.sh from your config)
# If none is found, the cover renders without a letterhead and a warning is printed.
#
# Dependencies: pandoc (required) + a PDF engine (weasyprint / wkhtmltopdf /
# tectonic / xelatex / pdflatex).

set -euo pipefail

SRC="${1:-}"
if [[ -z "$SRC" || ! -f "$SRC" ]]; then
  echo "usage: render-cover.sh path/to/cover.md" >&2
  exit 2
fi

if ! command -v pandoc >/dev/null 2>&1; then
  echo "ERROR: pandoc not found (brew install pandoc / apt-get install pandoc)." >&2
  exit 1
fi

TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIR="$(cd "$(dirname "$SRC")" && pwd)"
BASE="$(basename "$SRC" .md)"
PDF="$DIR/$BASE.pdf"

LETTERHEAD="${LETTERHEAD:-$TOOLS_DIR/letterhead.md}"

TMP="$(mktemp -t cover.XXXXXX.md)"
trap 'rm -f "$TMP"' EXIT

if [[ -f "$LETTERHEAD" ]]; then
  cat "$LETTERHEAD" >> "$TMP"
  printf '\n\n' >> "$TMP"
else
  echo "WARN: no letterhead found at $LETTERHEAD — rendering without one." >&2
fi

# Strip the leading `# Cover Letter …` H1 and HTML-comment metadata, keep the body.
awk '
  /^<!--/ { in_c=1 } in_c { if (/-->/) in_c=0; next }
  /^# / && !seen_h1 { seen_h1=1; next }
  { print }
' "$SRC" >> "$TMP"

# Pick a PDF engine.
PDF_ENGINE=""
for e in weasyprint wkhtmltopdf tectonic xelatex pdflatex; do
  if command -v "$e" >/dev/null 2>&1; then PDF_ENGINE="$e"; break; fi
done
if [[ -z "$PDF_ENGINE" ]]; then
  echo "ERROR: no PDF engine found — cover letters are PDF-only." >&2
  echo "  macOS: brew install weasyprint   |   Linux: pip install weasyprint" >&2
  exit 1
fi

pandoc "$TMP" -o "$PDF" --pdf-engine="$PDF_ENGINE"
echo "✓ wrote $PDF (engine: $PDF_ENGINE)"
