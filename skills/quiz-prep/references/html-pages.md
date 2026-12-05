# Interactive HTML study pages

Read this before building or editing any learner-facing HTML page (primer, mock, lesson). Every rule in the checklist below records a failure a learner reported on a shipped page.

## When HTML, when not

- HTML for interactive explanation and practice: progressive reveals, self-checks, timed mocks.
- PDF (e.g. LaTeX) for durable reading and annotation, if the course keeps notes that way.
- A notebook only when running code or changing parameters is itself part of learning the topic.

## File conventions

- **Safari on `file://` refuses anything through `../`**: scripts, fonts, images, even clicking a `../x.pdf` link. So every folder holding HTML keeps its own maths bundle (`quiz-assets/katex/`, via `scripts/vendor-katex.sh`) and its own page-image folder. A course-root `index.html` launcher links every page; Safari users open pages from it in the same tab. Symlinks do not help. Chrome and local HTTP servers are unaffected, so test in Safari.
- If you use a vendored MathJax bundle instead of KaTeX: it cannot autoload extensions, and `\boldsymbol` silently stops **all** typesetting. Use `\mathbf`.
- Page images: `<assessment>-pages/<pdf-stem>-pNNN.jpg` (zero-padded PDF page index).
- Each page with numeric keys has a checker beside it (`<page>-check.py`) that recomputes every key. `scripts/run-checkers.sh <course>` runs them all.

## Citations and page pop-ups

- Every source citation, and every named reference such as "Lecture Example 6.2" or "§7", is a link:
  `<a href="../../resources/<file>.pdf#page=N" data-pages="<pdf-stem>:20-31">Lec 2 pp. 20–31 (mass matrix)</a>`.
  `N` is the PDF page index, not the printed page number: check for an offset.
- Clicking opens one shared `<dialog>` showing those pages as JPGs from the page-image folder, with an "Open PDF" link. `templates/mock.html` contains the working dialog code; copy it.
- Render pages:
  - macOS (no poppler needed): `swift scripts/render-pdf-pages.swift in.pdf out-dir/<pdf-stem> [first] [last]`. Watch for `/Rotate` pages; do not pipe the renderer into `head` (SIGPIPE kills it).
  - Linux: `pdftoppm -jpeg -r 110 -f 20 -l 31 in.pdf out-dir/<pdf-stem>-p` then rename to `-pNNN.jpg`.
- A citation for a topic covers the **whole section** that teaches it, from its heading to its last worked example, with no pages skipped inside the range. Cite where a general form is defined, not only the one-case intro. A narrow range is fine only for one specific item, labelled as such. Separate adjacent links with " · ".
- The checker asserts every target PDF and every image exists (`templates/check.py` does), and should fail on a gap inside a cited page range. Spot-check that each page shows the cited content.

## Layout

- Self-contained and offline; light and dark colour tokens (`prefers-color-scheme`); reuse the palette of the course's existing pages.
- More than a few sections: a sticky 270px contents sidebar (`grid-template-columns: 270px minmax(0,1fr)`; `position: sticky; height: 100vh; overflow-y: auto`) with one link per section built from the headings, a per-section `done/total` score that turns green when complete, and links to sibling pages. Content column `min-width: 0`. Under 860px the sidebar moves to the top as a two-column link grid. Do not keep a second inline contents box.

## Checklist

### Teaching text, not a source dump

- Never paste slide text verbatim, even collapsed. Author the lesson: numbered parts in source order; within a part, motivation → definition → intuition → worked example → pitfall. Introduce each symbol before its first use.
- Turn slide lists into explanation around one organising idea (e.g. "rate sensors integrate and drift; absolute references correct them").
- Collapse each slide conflict into one short pitfall or exam-tip callout that states the answer to give.
- Keep process labels out of learner text (`generated`, "checked with sympy", "machine transcript"). Tell the learner only what affects trust ("supplementary example", "unofficial recollection").
- Put each worked example inline where it is needed, as a visually distinct block. State the complete **Question** before the **Solution**; never open with an unmotivated substitution ("change $b_1 \to 10+\Delta$").
- Never open a topic with a formula box. Fixed order: (1) the exam-style question the formula answers, in full, with its citation; (2) a symbol table (symbol, meaning, value in that question); (3) the picture or timeline, as a table; (4) the base equation; (5) each derived result built from it, with why. A formula whose letters the learner has not met is unreadable, however correct.
- Keep every check block self-contained: restate the given values (and redraw any grid, tableau or matrix it builds on) inside the block. Before handing over, grep checks for "same as", "above", "worked example", "previous" and fix each.
- Print the formulas each question needs beside it, in every worked example, check and hidden solution, including formulas the exam supplies on a formula sheet: the learner studies without that sheet. Show only the formulas that question uses, badged "provided" or "memorise".

### Show every process as tables

A procedure written as a paragraph cannot be followed. Show every multi-step method as the tables you would draw on paper.

- Before the method, define its working objects with one small concrete table: what a row, a column and an entry mean, and the key terms.
- Lay out a worked example as a sequence of tables, one per stage, each headed with what that stage does (e.g. simplex tableaux with a ratio column, a branch-and-bound node table, a payoff table with helper columns).
- Highlight the deciding entry in each table (pivot, chosen branch, winner); keep prose to the reason for each step.
- Hidden solutions use the same tables but show a different stage from the lesson's worked example.
- The checker recomputes every number in every table.

### Depth follows the assessment scope

- Full depth (every step, a real check) for what is examined: named key points, examinable derivations, definitions a True/False item can test. A short gist and one concept check for background and slides the lecturer called "not tested".
- Mark every part with a visible depth badge ("Quiz focus", "Idea only"), explained once at the top.
- Do not drill arithmetic the assessment cannot ask for (e.g. log calculations in a no-calculator quiz). Keep needed reference formulas in a collapsed "reference" block, but do not use folding to hide over-long text: rewrite background short.
- When a check is replaced, give it a new legend: saved progress is keyed by legend.

### Exercises that teach

- End every named part with a check that gives immediate feedback. Count the parts to confirm.
- Match the real assessment's format and difficulty (read the intel first). Prefer multi-step hand calculations, True/False built on real misconceptions with a one-line reason, and "predict the next move" reveals for derivations. Avoid one-step recall.
- Never print an answer directly after its question; reveal only after an attempt.
- Every distractor's feedback names the misconception it represents.
- Numeric inputs accept fractions such as `4/3`. Do not set `inputmode="decimal"` (iOS then has no `/` key).
- Compute every numeric answer independently in the checker, exactly (fractions or sympy), so a wrong key fails the build.

### Progress must survive a refresh

- Save each answered check in `localStorage` keyed by a stable identity (section id + legend, not position); assert uniqueness in the checker.
- Restore by replaying saved answers through the existing handlers, so feedback and tallies rebuild in one code path.
- Wrap every storage call in try/catch; provide a visible "Reset my answers" control.
- Test in a real browser: answer, reload, confirm; reset, confirm cleared.

### Rewrites keep coverage

- Before rewriting a page, record the set of cited source pages. Afterwards, re-cite every page that lost its citation or confirm it holds no teachable content.

### Rendering traps

- KaTeX does not render inside attributes such as `data-feedback`: use Unicode math there.
- If a build step splits HTML with a tag regex, keep raw `<` and `>` out of attributes and maths (`\lt`, `\gt`, entities).
- Show matrices as display math; give `.katex-display` `overflow-x: auto`.
- Break multi-part display equations with `\begin{aligned} … \end{aligned}` instead of one long scrolling line.
- Do not put display maths mid-sentence where trailing punctuation (`, so`, `.`) orphans onto its own line: finish the lead-in sentence with a colon, then the display block.
- Before handing off, open the page and confirm: no maths errors, no horizontal overflow at phone width, every check accepts its key and rejects a wrong value.
