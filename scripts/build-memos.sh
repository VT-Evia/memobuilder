#!/usr/bin/env bash
# Builds every Markdown memo in memos/ into a PDF and a DOCX under output/.
#
# Each memo must have YAML front matter with at least:
#   to:, from:, subject:
# The memo date is always stamped with today's date (the date the workflow
# runs), overriding anything in the file.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/memos"
OUT_DIR="$REPO_ROOT/output"
LATEX_TEMPLATE="$REPO_ROOT/templates/memo.latex"
REFERENCE_DOCX="$REPO_ROOT/templates/memo-reference.docx"
DOCX_FILTER="$REPO_ROOT/scripts/memo-header.lua"
TODAY="$(date '+%B %-d, %Y')"

# Extracts the YAML front matter block (between the first two '---' lines).
frontmatter() {
  awk '/^---[[:space:]]*$/{c++; next} c==1' "$1"
}

mkdir -p "$OUT_DIR"

shopt -s nullglob
files=("$SRC_DIR"/*.md)

if [ ${#files[@]} -eq 0 ]; then
  echo "::error::No .md files found in memos/. Add a memo there and push again."
  exit 1
fi

overall_status=0

for f in "${files[@]}"; do
  base="$(basename "${f%.md}")"
  echo "== Building $f =="

  fm="$(frontmatter "$f")"
  file_status=0
  for field in to from subject; do
    if ! printf '%s\n' "$fm" | grep -qE "^${field}:[[:space:]]*[^[:space:]]"; then
      echo "::error file=$f::Missing required front matter field '${field}:'. Add it to the YAML block at the top of the file."
      file_status=1
    fi
  done

  if [ "$file_status" -ne 0 ]; then
    overall_status=1
    continue
  fi

  pandoc "$f" \
    --from markdown \
    --template "$LATEX_TEMPLATE" \
    --pdf-engine=pdflatex \
    --metadata date="$TODAY" \
    -o "$OUT_DIR/$base.pdf"
  echo "  -> $OUT_DIR/$base.pdf"

  pandoc "$f" \
    --from markdown \
    --lua-filter "$DOCX_FILTER" \
    --reference-doc "$REFERENCE_DOCX" \
    --metadata date="$TODAY" \
    -o "$OUT_DIR/$base.docx"
  echo "  -> $OUT_DIR/$base.docx"
done

exit "$overall_status"
