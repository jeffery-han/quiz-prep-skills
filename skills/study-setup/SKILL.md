---
name: study-setup
description: One-time interview that records where a student's course information lives and how it may be collected — school, programme, learning platform, lecture recordings, past papers, peer channels, social media — and, for each source, whether the agent may collect it automatically, must ask first, or must leave it to the student. Writes study-sources.md, which quiz-prep and rednote read before collecting anything. Use when the user says setup, set up my school, configure sources, "where do my materials come from", or when quiz-prep finds no study-sources.md.
---

# Study setup: record the student's sources

Every school stores course information differently, and only the student knows which of it they may collect and how. This skill asks, and writes the answers to `study-sources.md`. It collects nothing itself.

## Where the file goes

Ask whether the current folder is **one course** or the **parent of several courses**.

- Parent folder: write `study-sources.md` there. It applies to every course inside.
- One course: write it in the course folder. If a parent profile exists, record only the rows that differ for this course; they override the parent's rows of the same source.

If the file already exists, show it and update only what the user changes. Never overwrite it wholesale.

## The interview

Ask in small batches, in the user's language. Accept "don't know" and "skip"; record them as `unknown`. Start from `templates/study-sources.md`.

1. **Who**: school, programme or major, current term. Nothing else personal: no student ID, email or name.
2. **Each source type** in the template's table, one at a time:
   - Is there one? Where is it: platform name, URL, or a local folder.
   - How can it be collected: an installed skill or tool for that platform (check your skill list, e.g. a skill named after the school's LMS), a browser, or the user dropping files into a folder under `resources/`.
   - **Collect**: which of the four levels below.
   - Rules or limits the user knows of: login-only, no redistribution, recordings removed after the term, past papers restricted to the library.
3. **Anything else**: a source the template lacks (a department wiki, a tutor's site, a shared drive). Add a row.

### Collect levels

| Level | Meaning for every skill that reads the profile |
|---|---|
| `auto` | May collect with the recorded method without asking again |
| `ask` | Ask the user once per session before collecting automatically. **Default** for anything unsure |
| `manual` | Never automate. Tell the user what is missing and where to drop it |
| `none` | Not available, or the user does not want it used |

While the user chooses, say plainly:

- Automated access to school systems can fall under the school's IT acceptable-use policy and the course's rules. The user decides; when they are unsure, use `ask`.
- **Social media** (RedNote and similar) can only be `ask`, `manual` or `none`. Automated access risks the user's own account (see the `rednote` skill's "Platform risk" section), so consent is per session and cannot be given in advance.
- **Past papers** stay local whatever the level: never commit, upload or publish them.

## Hard rules during setup

- Do not log in, open, test or fetch any source. This step only records.
- Never write passwords, tokens, cookies or session links into the file. A login page URL is fine.
- Show the finished file and get the user's confirmation before saving.

## Finish

Tell the user which sources are `auto`, `ask`, `manual` and `none`, and that `quiz-prep` and `rednote` will follow them. Then offer, once: a short anonymised summary (school, programme, platform names, collection methods, no URLs behind a login and no names) that they can share so the toolkit can support their school. Write it only if they say yes.
