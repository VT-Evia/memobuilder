# Memo Builder

Drop a Markdown file into `memos/`, push it, and GitHub Actions builds a
formatted memorandum for you — as both a PDF and a Word (.docx) file —
using [Pandoc](https://pandoc.org/). No local setup required.

## How to write a memo

1. Copy `memos/example-memo.md` to a new file in `memos/`, e.g.
   `memos/my-memo.md` (or just edit the example file directly).
2. Add YAML front matter at the top with **`to`**, **`from`**, and
   **`subject`** — these fill in the memo header:

   ```markdown
   ---
   to: Professor Jane Smith, Department Chair
   from: Alex Student
   subject: Proposal for Spring Capstone Research Topic
   ---

   ## Purpose

   Your memo body goes here, written in standard Markdown: headings,
   **bold**, *italics*, lists, tables, links, etc.
   ```

   You do **not** need to add a date — the workflow automatically stamps
   the memo with the date it was built.

3. Commit and push your `.md` file inside `memos/`.

## Getting your PDF and DOCX

Pushing a change to any `.md` file in `memos/` triggers the **Build
memorandum** GitHub Action automatically. To download the results:

1. Go to the **Actions** tab of this repository.
2. Open the most recent **Build memorandum** run.
3. Scroll to **Artifacts** at the bottom of the run summary page.
4. Download **memos-pdf** and/or **memos-docx** (zip files containing your
   memo in each format).

You can also trigger a build manually from the Actions tab using
**Run workflow**, or open the run for a specific commit/PR to fetch that
version's artifacts.

If a required field (`to`, `from`, or `subject`) is missing from a memo's
front matter, the build will fail with an error pointing at the file and
field that needs to be fixed — check the Actions log for details.

## Multiple memos

Every `.md` file in `memos/` is built independently, so you can keep more
than one memo in the repository at a time (e.g. one per assignment); each
produces its own PDF and DOCX named after the source file.

## Repository layout

```
memos/                    Drop your memo .md files here
templates/
  memo.latex               Pandoc LaTeX template used for the PDF
  memo-reference.docx       Pandoc reference doc used for DOCX styling
scripts/
  build-memos.sh            Builds every memo in memos/ into output/
  memo-header.lua            Pandoc filter that adds the header to DOCX output
.github/workflows/
  build-memo.yml             GitHub Actions workflow (installs Pandoc + LaTeX,
                              runs the build script, uploads artifacts)
```

## Building locally (optional)

If you have [Pandoc](https://pandoc.org/installing.html) and a LaTeX
distribution (e.g. TeX Live, MacTeX, or MiKTeX with `pdflatex`) installed,
you can build locally instead of waiting on GitHub Actions:

```sh
./scripts/build-memos.sh
```

Output files are written to `output/`.
