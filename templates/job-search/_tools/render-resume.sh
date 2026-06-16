#!/usr/bin/env bash
# render-resume.sh — render a per-role resume Markdown to DOCX + PDF.
#
# Usage:  render-resume.sh path/to/<company-slug>-<role-slug>.md
# Output: <same-dir>/<slug>.docx and <slug>.pdf
#
# Contract (relied on by job-search-draft.md Step 3b.6/3b.7 + resume-judge.md):
#   - Always produces the DOCX.
#   - Prints the first 30 lines of the DOCX text extraction (sanity / mojibake check).
#   - Prints `PAGES: N` — a real page count of the produced PDF (the 2-page gate).
#
# Dependencies: pandoc (required). A PDF engine (one of: weasyprint, wkhtmltopdf,
# tectonic, xelatex, pdflatex) for the PDF + page count. If no PDF engine is found,
# the DOCX still renders and the script prints `PAGES: unknown (no PDF engine)`.

set -euo pipefail

SRC="${1:-}"
if [[ -z "$SRC" || ! -f "$SRC" ]]; then
  echo "usage: render-resume.sh path/to/resume.md" >&2
  exit 2
fi

if ! command -v pandoc >/dev/null 2>&1; then
  echo "ERROR: pandoc not found. Install it:" >&2
  echo "  macOS:  brew install pandoc" >&2
  echo "  Linux:  sudo apt-get install -y pandoc   # or your distro's package" >&2
  exit 1
fi

DIR="$(cd "$(dirname "$SRC")" && pwd)"
BASE="$(basename "$SRC" .md)"
DOCX="$DIR/$BASE.docx"
PDF="$DIR/$BASE.pdf"

# ── DOCX (always) ────────────────────────────────────────────────────────────
pandoc "$SRC" -o "$DOCX"
echo "✓ wrote $DOCX"

# ── DOCX text-extraction sanity check (first 30 lines) ───────────────────────
echo "── DOCX text (first 30 lines) ──"
pandoc "$DOCX" -t plain 2>/dev/null | sed -n '1,30p' || echo "(could not extract text)"
echo "────────────────────────────────"

# ── Pick a PDF engine ────────────────────────────────────────────────────────
PDF_ENGINE=""
for e in weasyprint wkhtmltopdf tectonic xelatex pdflatex; do
  if command -v "$e" >/dev/null 2>&1; then PDF_ENGINE="$e"; break; fi
done

if [[ -z "$PDF_ENGINE" ]]; then
  echo "WARN: no PDF engine found — skipping PDF. Install one for the page-count gate:" >&2
  echo "  macOS:  brew install weasyprint   (or basictex for xelatex)" >&2
  echo "  Linux:  pip install weasyprint    (or apt-get install wkhtmltopdf)" >&2
  echo "PAGES: unknown (no PDF engine)"
  exit 0
fi

pandoc "$SRC" -o "$PDF" --pdf-engine="$PDF_ENGINE"
echo "✓ wrote $PDF (engine: $PDF_ENGINE)"

# ── Page count ───────────────────────────────────────────────────────────────
pages=""
if command -v pdfinfo >/dev/null 2>&1; then
  pages="$(pdfinfo "$PDF" 2>/dev/null | awk '/^Pages:/ {print $2}')"
fi
if [[ -z "$pages" ]] && command -v python3 >/dev/null 2>&1; then
  pages="$(python3 - "$PDF" <<'PY' 2>/dev/null || true
import sys
try:
    from pypdf import PdfReader
except Exception:
    try:
        from PyPDF2 import PdfReader
    except Exception:
        sys.exit(0)
try:
    print(len(PdfReader(sys.argv[1]).pages))
except Exception:
    pass
PY
)"
fi
if [[ -z "$pages" ]]; then
  # Last-resort heuristic: count /Type /Page (not /Pages) objects.
  pages="$(grep -aoE '/Type[[:space:]]*/Page[^s]' "$PDF" | wc -l | tr -d ' ')"
fi

echo "PAGES: ${pages:-unknown}"
