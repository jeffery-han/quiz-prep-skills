# AGENTS.md

This repository ships three agent skills. If your agent has no skill loader, use this file as the router.

| When the user wants… | Read and follow |
|---|---|
| Practice questions, a mock or predicted paper, grading of an attempt, exam/quiz preparation | `skills/quiz-prep/SKILL.md` (and, before building any HTML page, `skills/quiz-prep/references/html-pages.md`) |
| What people on 小红书 / RedNote say about something (exam recollections, reviews, tips) | `skills/rednote/SKILL.md` |
| Set up their school: where course materials live and which may be collected automatically | `skills/study-setup/SKILL.md` |

Paths inside a `SKILL.md` are relative to that file's folder.

## Rules for changing this repository

- Keep the skills general: no personal data, real course materials or past papers, and no machine-specific paths except as labelled examples.
- A rule added to a skill should record a real failure. Keep each `SKILL.md` readable in one sitting.
- After changing a template, copy `templates/check.py` into a scratch folder beside a filled-in `mock.html` and `.md`, then run it.
