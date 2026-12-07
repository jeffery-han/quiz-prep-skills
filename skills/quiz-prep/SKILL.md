---
name: quiz-prep
description: Run the full exam-preparation loop for a university course — a light primer only, then gather unofficial past-paper intelligence, build a source-grounded prediction paper as an answer-free interactive HTML, let the learner sit it cold, grade their submitted answers (typed or scanned handwriting), diagnose and retry every mistake (the main focus), and fold the corrections back into the course notes. Use when the learner asks for practice questions, a mock paper, a predicted quiz/test, grading of an attempt, or says they want to be tested on a course.
---

# Quiz and exam preparation loop

Learning happens when the learner sits a paper cold, finds out exactly why each lost mark was lost, and retries a fresh variant. Everything before that is setup. Keep priming to about a fifth of the learner's time. If you are writing a long explainer before the learner has attempted a question, stop and build the mock.

Files this skill ships (paths relative to this `SKILL.md`):

| File | Use |
|---|---|
| `references/html-pages.md` | Read **before building any HTML page** (primer, mock, lesson) |
| `templates/intel.md`, `templates/mistakes.md` | Starting points for the evidence file and the mistakes log |
| `templates/mock.html`, `templates/mock-key.md`, `templates/check.py` | The cold-mock trio: answer-free paper, key + rubric, key checker |
| `scripts/run-checkers.sh <dir>` | Runs every `*-check.py` / `*-check.mjs` under a folder; run before handing over any page with a key |
| `scripts/render-pdf-pages.swift` | macOS: render PDF pages to JPGs for citation pop-ups (Linux: `pdftoppm`, see html-pages.md) |
| `scripts/vendor-katex.sh <dir>` | Copies KaTeX into `<dir>/quiz-assets/katex/` so pages render offline |

If the project has its own conventions file (`AGENTS.md`, `CLAUDE.md`, a course `STATUS.md`), it wins over the defaults here: folder names, file prefixes, where state is tracked.

## Start here: find the current step

1. Read the course's progress file if there is one (`STATUS.md` or similar). Otherwise the current step is the `Current step:` line at the top of `quizzes/<assessment>/<assessment>-intel.md`.
2. Read `<assessment>-intel.md` and `<assessment>-mistakes.md` if they exist.
3. Resume at the first step below that is not done. Do not rebuild a file that exists.
4. When a step finishes, record the next step in the progress file, in the same change.

`<assessment>` is `quiz-01`, `quiz-02`, … or `final` (follow any existing pattern in the course, e.g. `quiz-2`).

## Folder layout: one folder per assessment

```text
<course>/
  resources/            # slides, readings, transcripts (source of truth)
  notes/                # the course's durable notes, if any
  tests/                # official past papers (often restricted: do not commit/publish)
  quizzes/
    quiz-01/
      quiz-01-intel.md  quiz-01-mistakes.md
      quiz-01-primer.html  quiz-01-mock-a.html  quiz-01-mock-a.md  quiz-01-mock-a-check.py
      quiz-01-pages/    # rendered source pages for citation pop-ups
      quiz-assets/      # this folder's own KaTeX copy and figures
      attempts/         # the learner's scanned scripts
    final/ …
```

- Each assessment folder is self-contained (its own maths bundle, page images, figures): Safari on `file://` refuses to load anything through `../`. Copy a shared figure rather than linking across folders.
- Links inside a page: siblings by bare name; source PDFs as `../../resources/<file>.pdf#page=N`.
- Give the course root an `index.html` launcher that links every page (Safari users open pages from it).

## Step 1 – Sync sources (every session, before anything else)

A mock built on stale sources teaches wrong formulas and misses topics.

- Read `study-sources.md` in the course folder and its parent (course rows override parent rows). It says where each source lives, how to collect it, and its collect level: `auto` collect, `ask` ask once this session first, `manual` never automate (tell the learner what is missing and where to drop it), `none` skip. If there is none, offer the `study-setup` skill once, then treat every source as `ask`.
- Within those levels, run the course platform's sync tool or skill if one is installed: slides, lecture transcripts, announcements, assessment pages. Otherwise ask the learner for what is missing.
- List every lecture week and slide deck up to the assessment and mark each **local** or **missing**. Tell the learner what is missing before continuing.
- Never report an item as "not posted" without having actually looked (a screenshot of the page, not an assumption).
- Read the official announcement for date, venue, duration, format, aids and scope. Record them with their source.

## Step 2 – Gather evidence into `<assessment>-intel.md`

Start from `templates/intel.md`. Check sources in this order:

1. **Official past papers**: the highest-priority source for a final. If none are local, fetch them (or ask the learner for them) before writing intel, a primer or a mock, and say so up front; never build final material from unofficial archives while official papers are unfetched. Reserve the two most recent for the last two steps of the final protocol; do not reuse their numbers in mocks.
2. **Lecturer statements**: the announcement, and scope or "this will be tested" remarks in transcripts (cite week and file).
3. **Peer material**: tutor decks, class chat exports, shared archives.
4. **Social-media recollections**, e.g. RedNote via the `rednote` skill in this repository. Its automated routes put the user's RedNote account at risk: follow its "Platform risk" section (consent first, or the manual route).

Classify every claim:

| Evidence | Trust | Use |
|---|---|---|
| Format: counts, types, duration, aids, scope boundary | High when official or when several independent people agree | Sets the mock's structure |
| Question text | Medium | Re-derive; wording is approximate |
| Student answer keys | Low | Never adopt; re-derive every answer |

Also record:

- **The scope boundary**, with its exact source (announcement line, slide number, lecturer remark). Re-check it when a new source arrives.
- **A convention list**: every formula whose form differs between textbooks, checked against the **course slides** with page numbers (e.g. a Gini impurity of `½(1 − Σp²)` vs `1 − Σp²`). Every page built later uses these conventions.
- **Conflicts**, shown as both readings, not smoothed into one.

Everything from student recollection is unofficial: label it so in every file it reaches. Never state a date, time or venue from student posts.

## Step 3 – Light primer

`<assessment>-primer.html`: per in-scope topic, the idea in two or three sentences, the base equations, then each derived formula as a short derivation chain from them (a few lines, collapsible; full proofs stay out), one worked example, one or two checks with immediate feedback. Link to an existing study page instead of rewriting it. Skip topics the learner already passes.

**When the learner asks for more explanation of one part**, rebuild that part from zero, answer in chat, then fold it into the page as a collapsible "Start here" block:

1. Start from the physical picture or an everyday analogy, then the course's own diagram (cite the slide).
2. Define every symbol in a table before use: what it means and who controls it ("you design this" vs "given").
3. Derive each formula in a few lines from that picture, so it is never a bolt-on.
4. Translate each condition into plain words and say what breaks without it.
5. One small worked example with an explicit check (substitute back), and say why the result has its shape.
6. End with a one-line method to remember and one self-check question.
7. Check against the source slides; fix the existing page where it disagrees.

## Step 4 – Guided mock (optional; when the learner cannot yet attempt the paper)

`<assessment>-mock-a-guided.html`: a full paper in the real format, broken into checked steps. The learner answers each step first; the hint and worked line open only after an attempt.

## Step 5 – Cold mock

Three files, kept separate on purpose (start from the templates):

- `<assessment>-mock-<x>.html` – the paper with **no answers in it**. Real section counts, question types, marks and time limit; a timer; autosave; an "answered on paper" toggle; an export button producing one plain-text block (paper name, key-file path, marks, elapsed time, each answer, `<blank>` markers) that can be pasted into a fresh conversation for grading.
- `<assessment>-mock-<x>.md` – questions, full key, a per-checkpoint marking rubric with a stated total, and "common wrong paths and what each implies" for every question.
- `<assessment>-mock-<x>-check.py` – recomputes every key. Run `scripts/run-checkers.sh <course>` before handing the paper over.

Rules for the paper:

- Mirror the real format. Do not replace free response with multiple choice because it is easier to mark.
- Honour the real aids. No calculator means numbers that work by hand, or a supplied table.
- Use new numbers and a different angle from every existing page. Search the notes and earlier mocks for your worked values first.
- Follow the convention list from the intel file.
- Pitch difficulty at or slightly above the real paper: real papers tend to run harder than recollections suggest.
- Include one unseen item from an in-scope topic that circulating papers omit, labelled as a prediction in the `.md`.

The learner sits it closed book and timed, handwritten when the real paper is handwritten. Scans go to `attempts/<paper>-<date>.pdf` (or `.jpg`).

## Step 6 – Grade

Mark against the rubric part by part and state the total.

- Give method marks where the approach was right; say which checkpoint earned them.
- A blank is **blank, not wrong**. Report blanks separately: out of time, or out of knowledge?
- Separate arithmetic slips from concept errors.
- State how sure each mark is: *derivable* (mark firmly), *convention-dependent* (say what the course material supports), or *disputed* (show both readings and which is safer to write).
- Where the learner was wrong, show the correct derivation, not only the answer.
- Save the grading as `<assessment>/<paper>-attempt-<date>-marked.md`, one per sitting, extended as later questions are graded: marks by rubric item, a transcription of what was written (tables, matrices, key numbers), the verdict and correct value for each lost mark, and mistakes-log numbers. Later sessions read this file instead of re-reading the scan.

## Step 7 – Retrain on every mistake (most of the time goes here)

For each wrong or blank item, largest mark loss first:

1. **Diagnose**: quote what was written, name the step that went wrong, and say whether it was a slip, a concept gap or a misread question.
2. **Teach only that gap**, from zero if needed (Step 3's "Start here" method).
3. **One rule to remember**, in one line.
4. **Retry** on a fresh variant. The item stays open until the retry is right.

Log each item in `<assessment>-mistakes.md` (`templates/mistakes.md`). Then run the next cold mock weighted toward the open items, and repeat steps 5–7.

## Step 8 – Fold back into the notes

For each mistake that showed a real gap (not a slip): add the explanation to the course's teaching notes and its short form to the review notes, rebuild them, and correct any mock wording the grading showed to be wrong, saying so openly. If the course has no notes for that topic yet, add a "Start here" block to the relevant study page and record the gap.

## Final-exam protocol

Write the chosen steps as a table in `final/final-intel.md` and track the current step.

| Step | Material | Mode |
|---|---|---|
| 1 | `final-primer.html` | Light primer, one card per examined topic |
| 2 | `final-mock-a-guided.html` | Full paper as checked steps |
| 3 | Mock B | Cold, full length, handwritten; graded |
| 4 | Retrain | Every lost mark, logged in `final-mistakes.md` |
| 5 | Mock C | Cold, new numbers, weighted to the open mistakes |
| 6 | Hard mock H | Cold, wider topic range and harder traps than past papers |
| 7 | Second most recent official paper | Cold, exam conditions; graded and retrained |
| 8 | Most recent official paper | Dress rehearsal, then a re-test built from the mistakes log |

Short on time: keep steps 1, 3, 4 and 7. Start by carrying forward open items from the course's quiz mistake logs; they best predict marks lost in the final.

## Always

- Re-derive every answer independently and sanity-check it (a probability lies in [0, 1]; a decoded value lies inside its interval).
- Never invent policies, weightings, dates or official interpretations.
- In a terminal chat, write maths in Unicode (`x² + 2x`, `Σ`, `≤`) with matrices in aligned code blocks, not raw LaTeX. Restate a formula where you use it instead of writing "from (4.3)".
- Keep each course's material inside its own folder. Official past papers are often restricted: never commit or publish them.
