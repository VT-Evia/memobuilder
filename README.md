# Memo Builder

A classroom-ready template repository: write a memorandum in Markdown,
push it, and GitHub Actions automatically produces a properly formatted
**PDF** and **Word (.docx)** version of it, ready to download and submit.
No software to install, no manual formatting — [Pandoc](https://pandoc.org/)
and a memo-specific template do the work.

This README has two parts:

- **[For students](#for-students)** — how to write and submit a memo.
- **[How it works](#how-it-works)** — what actually happens when you push,
  for anyone curious or extending the template.

---

## For students

### 1. Get your own copy of this repository

If your instructor gave you this repo as a GitHub Template, click **Use
this template** on GitHub to create your own copy. Otherwise, clone it
directly. Either way, you'll be working inside your own repository from
here on.

### 2. Write your memo as a Markdown file

Every memo lives in the `memos/` folder as a single `.md` file. Start from
the example:

1. Copy `memos/example-memo.md` to a new file, e.g. `memos/memo1.md`
   (or just edit `example-memo.md` directly if you only need one memo).
2. At the very top of the file, add a **YAML front matter block** — three
   dashes, your header fields, three dashes — followed by your memo body
   in plain Markdown:

   ```markdown
   ---
   to: Professor Jane Smith, Department Chair
   from: Alex Student
   subject: Proposal for Spring Capstone Research Topic
   ---

   ## Purpose

   This memorandum proposes a research topic for the Spring capstone
   project and requests approval to proceed with the literature review
   phase.

   ## Background

   Over the past semester, coursework has highlighted a gap in how small
   organizations evaluate the return on investment of automation tooling.

   ## Timeline

   | Milestone         | Target Date |
   |--------------------|-------------|
   | Literature review   | Week 3      |
   | Draft findings       | Week 12     |
   ```

### 3. Front matter fields

| Field     | Required? | Appears as | Notes |
|-----------|-----------|------------|-------|
| `to`      | **Yes**   | `To:`      | Recipient name/title. |
| `from`    | **Yes**   | `From:`    | Your name. |
| `subject` | **Yes**   | `Re:`      | The memo's subject line. |
| `date`    | No        | `Date:`    | **Ignored even if you set it** — see below. |

The date is always filled in automatically with the date the memo is
built (i.e. the date you push, or the date you last re-run the workflow),
so you never need to set it yourself. If you do include a `date:` field
anyway, it's simply overwritten — it will never appear in your output.

Everything after the closing `---` is your memo body, written in
standard Markdown: headings (`##`), **bold**, *italics*, bullet and
numbered lists, tables, links, block quotes, and even inline LaTeX math
(`$...$`) all work.

### 4. Commit and push

```sh
git add memos/memo1.md
git commit -m "Add memo1"
git push
```

Any push that adds or changes a `.md` file inside `memos/` automatically
triggers the build — you don't need to do anything else.

### 5. Download your PDF and DOCX

1. On GitHub, open your repository and click the **Actions** tab.
2. Click the most recent **Build memorandum** run (it should be running
   or have a green check next to it — this usually takes about a minute).
3. Scroll down to the **Artifacts** section at the bottom of the run
   summary page.
4. Download **memos-pdf** and/or **memos-docx**. Each is a `.zip`
   containing your memo(s) — unzip it to get the actual `.pdf`/`.docx`
   file(s), named after your source file (e.g. `memo1.pdf`).

You can also start a build manually at any time without pushing new
changes: go to **Actions → Build memorandum → Run workflow**.

Artifacts are attached to the specific workflow run that produced them,
so if you push again later, go back to Actions and open the newest run to
get the latest version.

### 6. If the build fails

Click into the failed run and expand the **Build memos** step to read the
log. The most common cause is a missing required field — the error will
name the exact file and field, for example:

```
::error file=memos/memo1.md::Missing required front matter field 'subject:'.
Add it to the YAML block at the top of the file.
```

Fix the front matter, commit, and push again.

Other things to check if a build fails unexpectedly:

- The `---` lines around your front matter must be exactly `---` on
  their own line, with nothing else on that line.
- Field names must be lowercase (`to`, `from`, `subject`), followed by a
  colon and a value.
- Your file must end in `.md` and live directly in `memos/` (subfolders
  aren't scanned).

### Multiple memos

You can keep more than one memo in the repo at once — every `.md` file in
`memos/` is built independently into its own PDF and DOCX, named after
that file. Useful if you're submitting one memo per assignment over the
semester and want a running history in one repository.

---

## How it works

This section explains the full pipeline for anyone who wants to
understand, debug, or customize it (e.g. an instructor adjusting the
memo's look).

### Overview

```
memos/*.md  --(pandoc)-->  PDF   (via templates/memo.latex)
            --(pandoc)-->  DOCX  (via templates/memo-reference.docx
                                   + scripts/memo-header.lua)
```

Everything runs inside `.github/workflows/build-memo.yml`, a GitHub
Actions workflow. On every push that touches a file under `memos/`
(or a manual "Run workflow" click), GitHub spins up a temporary
Ubuntu VM and does the following:

1. **Checks out the repository** (`actions/checkout`).
2. **Installs Pandoc** using the `r-lib/actions/setup-pandoc` action —
   this downloads a prebuilt Pandoc binary rather than compiling
   anything, so it's fast.
3. **Installs a minimal LaTeX distribution** (`texlive-latex-base`,
   `texlive-latex-recommended`, `texlive-fonts-recommended` via `apt-get`)
   — this provides `pdflatex`, which Pandoc calls out to in order to
   actually typeset the PDF. Pandoc itself doesn't render PDFs; it
   converts Markdown into a `.tex` file and hands it to a LaTeX engine.
4. **Runs `scripts/build-memos.sh`**, which does the real work (see
   below).
5. **Uploads `output/*.pdf` and `output/*.docx`** as two separate
   workflow artifacts (`memos-pdf`, `memos-docx`) using
   `actions/upload-artifact`. These are what you download from the
   Actions run page — they are *not* committed back into the repository
   (`output/` is git-ignored), so the repo stays clean and each run's
   artifacts are self-contained.

### `scripts/build-memos.sh`

For each `.md` file in `memos/`, the script:

1. **Extracts the YAML front matter** (the text between the first two
   `---` lines) using `awk`, and checks that `to:`, `from:`, and
   `subject:` are all present with a non-empty value. If any are
   missing, it prints a `::error file=...::` message — GitHub Actions
   recognizes this format and surfaces it as an annotation directly on
   the failed run — and the whole job exits non-zero (fails), so a
   student can't silently get a malformed memo.
2. **Computes today's date** once (`date '+%B %-d, %Y'`, e.g.
   `July 22, 2026`) and passes it to Pandoc as `--metadata date=...`.
   Metadata passed on the command line always overrides any `date:` a
   student put in their front matter, which is why the date field is
   effectively "read-only" from the student's perspective.
3. **Runs Pandoc twice** per file — once per output format, because PDF
   and DOCX need different mechanisms to get the memo header (To/From/
   Date/Re) into the output, explained next.

### Producing the PDF: a custom Pandoc LaTeX template

`templates/memo.latex` is a Pandoc **template** (not a Lua filter): it's
the LaTeX document Pandoc fills in, with placeholders like `$body$`,
`$to$`, `$from$`, `$date$`, `$subject$` substituted directly by Pandoc's
own templating engine before the `.tex` is compiled.

It started from Pandoc's built-in default LaTeX template (dumped via
`pandoc -D latex`) — this keeps all of Pandoc's usual document handling
(tables, images, syntax-highlighted code blocks, hyperlinks, Unicode via
`fontenc`/`inputenc`, etc.) working correctly for whatever a student
writes. The only real change is the title section: instead of an
article-style `\maketitle`, it renders:

```
MEMORANDUM              (centered, bold)

To:    <to>
From:  <from>
Date:  <date>
Re:    <subject>
────────────────────────────────────

<memo body>
```

using a two-column LaTeX `tabular` for the header block and `\hrulefill`
for the divider line beneath it. The build command is:

```sh
pandoc memo.md --template templates/memo.latex --pdf-engine=pdflatex \
  --metadata date="$TODAY" -o memo.pdf
```

### Producing the DOCX: a reference doc + a Lua filter

Word's `.docx` format doesn't work with Pandoc templates the way LaTeX
does — Pandoc's DOCX writer always emits its own OOXML structure, and you
control its *look* via a **reference document** (an actual `.docx` whose
paragraph/table styles Pandoc copies), and its *content* via **Lua
filters**, which can rewrite the document's structure before it's
written out.

- **`templates/memo-reference.docx`** started from Pandoc's built-in
  default reference doc (`pandoc --print-default-data-file
  reference.docx`), with the `Title` and `Heading 1–3` styles edited
  (via the underlying `styles.xml`, since python-docx/Word aren't needed
  to hand-edit style colors) to plain black instead of Pandoc's default
  blue accent, and the `Title` style resized down from a 18pt book-title
  size to a more memo-appropriate 16pt. Everything else — margins,
  fonts, `Table` style, spacing — is Pandoc's normal default.

- **`scripts/memo-header.lua`** is a Pandoc filter (`--lua-filter`) that
  runs on the parsed document *before* it's written to DOCX. It reads
  the same `to`/`from`/`date`/`subject` metadata used by the PDF
  pipeline, and:
  1. Prepends a centered "MEMORANDUM" paragraph, tagged with the custom
     Word style `Title` (via a `custom-style` Div attribute, which
     Pandoc's DOCX writer honors).
  2. Prepends a borderless 2-column table for To/From/Date/Re, built
     with `pandoc.SimpleTable` / `pandoc.utils.from_simple_table`.
  3. Prepends a horizontal rule (Pandoc renders this as a native Word
     horizontal-line element, not a plain border).
  4. Clears `title`/`author`/`date` from the document's metadata before
     handing it back — otherwise Pandoc's DOCX writer would *also*
     auto-generate its own title block from the `date` metadata (a
     leftover, unstyled paragraph above our custom header), since it
     does this by default whenever those fields are set, independently
     of any filter.

  The build command is:

  ```sh
  pandoc memo.md --lua-filter scripts/memo-header.lua \
    --reference-doc templates/memo-reference.docx \
    --metadata date="$TODAY" -o memo.docx
  ```

### Why two different mechanisms for one header?

Because PDF and DOCX generation in Pandoc are fundamentally different
pipelines: LaTeX output is entirely template-substitution-based (Pandoc
never touches the *document structure*, just fills in `$variables$`
around the converted body), while DOCX output has no template step at
all — Pandoc always generates the OOXML body structure itself, and the
only ways to influence it are the reference doc (styling) and Lua
filters (structure/content). Keeping both header definitions logically
in sync (same four fields, same order) is a manual invariant to be aware
of if you ever edit one and not the other.

### Repository layout

```
memos/                       Students' memo .md files live here
  example-memo.md             Sample memo demonstrating the front matter
                               and a few Markdown features
templates/
  memo.latex                  Pandoc LaTeX template used for the PDF
  memo-reference.docx          Pandoc reference doc used for DOCX styling
scripts/
  build-memos.sh                Validates front matter and builds every
                                 memo in memos/ into output/*.pdf/.docx
  memo-header.lua                 Pandoc Lua filter that injects the
                                   MEMORANDUM header into DOCX output
.github/workflows/
  build-memo.yml                   GitHub Actions workflow: installs
                                    Pandoc + LaTeX, runs the build script,
                                    uploads output/ as artifacts
output/                        Generated locally by the build script;
                                git-ignored, not committed
```

### Building locally (optional)

If you have [Pandoc](https://pandoc.org/installing.html) and a LaTeX
distribution providing `pdflatex` (TeX Live, MacTeX, or MiKTeX) installed,
you can build without waiting on GitHub Actions:

```sh
./scripts/build-memos.sh
```

Output files are written to `output/`.

### Customizing the template (for instructors)

- **Look and feel of the PDF**: edit `templates/memo.latex` directly —
  it's plain LaTeX with `$variable$` placeholders. Common tweaks: margins
  (`\usepackage[margin=1in]{geometry}` line), font (add `mainfont`
  handling or swap `lmodern`), or adding a logo/letterhead above
  "MEMORANDUM" with `\includegraphics`.
- **Look and feel of the DOCX**: open `templates/memo-reference.docx` in
  Word, adjust styles (Title, Heading 1–3, Normal, Table) via Word's
  built-in style editor, and save. No need to hand-edit XML — that was
  only necessary the first time because Word wasn't available in the
  environment that built this template.
- **Additional header fields** (e.g. `cc:`): add the field to both
  `templates/memo.latex` (a new row in the `tabular`) and
  `scripts/memo-header.lua` (a new row in the table + reading the new
  metadata key), and update the required-fields check in
  `scripts/build-memos.sh` if it should be mandatory.
