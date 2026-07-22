# Memo Builder

This template turns a simple text file into a professionally formatted
memo — automatically, as a PDF you can download and submit.

You don't need to install anything or know how to code. You just need to
write your memo in a text file and push it to GitHub.

## Step 1: Write your memo

Open `memos/example-memo.md` and use it as your starting point (or copy
it to a new file in the `memos` folder if you're writing more than one
memo).

At the very top of the file, fill in three lines: **who it's to, who
it's from, and the subject**. Leave the three dashes (`---`) above and
below them exactly as they are:

```
---
to: Professor Jane Smith
from: Alex Student
subject: Proposal for Spring Capstone Research Topic
---
```

You don't need to add a date — that's filled in automatically with
today's date.

Everything below the second `---` is the body of your memo. Write it
like a normal document:

- Start a heading with `##`
- Make text **bold** with `**two asterisks**`
- Make a list by starting each line with `-` or a number

For example:

```
---
to: Professor Jane Smith
from: Alex Student
subject: Proposal for Spring Capstone Research Topic
---

## Purpose

This memo proposes a research topic for the Spring capstone project.

## Next Steps

- Finish the literature review
- Schedule a meeting to discuss
```

## Step 2: Save and submit your changes

Commit and push your file, just like any other change:

```
git add memos/example-memo.md
git commit -m "Add my memo"
git push
```

## Step 3: Download your PDF

1. On GitHub, open your repository in a browser.
2. Click the **Actions** tab near the top.
3. Click the most recent run at the top of the list (it may still be
   running — wait a minute for the green checkmark).
4. Scroll down to **Artifacts** and click **memo-pdf** to download it.
   It downloads as a `.zip` file — open it to find your memo's PDF
   inside.

That's it. Every time you push a change to a file in `memos`, a new PDF
is built automatically and shows up the same way.

## If something goes wrong

Click into the failed run (it'll have a red X instead of a green check)
and look at the **Build memos** step. The most common problem is a
missing `to`, `from`, or `subject` line — the message will tell you
exactly which file and which line is missing. Fix it, save, and push
again.

## Repository contents

- `memos/` — this is the only folder you need to touch. Your memo files
  go here.
- `templates/`, `scripts/`, `.github/` — these make the PDF formatting
  work behind the scenes. You shouldn't need to open them.
