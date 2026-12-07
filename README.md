# quiz-prep-skills

Three agent skills for exam preparation. They use the open `SKILL.md` format, so they work in Claude Code, Codex and any agent that can read a Markdown file.

- **`quiz-prep`**: the full mock-first loop. You sync the sources, gather past-paper intelligence, read a light primer and sit an answer-free cold mock. The agent grades your attempt, retrains you on every mistake with a fresh variant, and folds the fixes back into your notes.
- **`study-setup`**: a one-time interview. You record your school, where each kind of course material lives (learning platform, lecture recordings, past papers, group chats, social media) and whether the agent may collect it automatically, must ask first, or must leave it to you. It writes `study-sources.md`, which the other two skills follow.
- **`rednote`**: read-only research on 小红书 / RedNote. It finds exam recollections, reviews and tips that web search never indexes, and writes them up with a sources table and trust ratings. `quiz-prep` uses it in Step 2.

## Install

```sh
git clone https://github.com/jeffery-han/quiz-prep-skills.git
cd quiz-prep-skills && ./install.sh
```

`install.sh` symlinks every skill into every agent folder it finds (`~/.claude/skills`, `~/.codex/skills`, `~/.agents/skills`), so `git pull` updates them. It never overwrites an existing skill.

| Agent | What to do |
|---|---|
| Claude Code | `./install.sh`, or `./install.sh <project>/.claude/skills` for one project |
| Codex | `./install.sh` (uses `~/.codex/skills`) |
| Anything else | Point the agent at `AGENTS.md` in this repo, or paste `skills/quiz-prep/SKILL.md` into its system prompt or rules file |

Optional: the faster RedNote route is an MCP server. Setup takes about two minutes: [`skills/rednote/references/mcp-setup.md`](skills/rednote/references/mcp-setup.md). Without it, `rednote` drives a browser instead.

> **Account risk.** RedNote restricts automated access. The MCP and browser routes use your own logged-in account, which can be rate-limited, restricted or banned by RedNote. The skill asks before automating and stops at the first captcha or "abnormal activity" notice. The manual route (you search, paste the notes, the agent writes up) avoids the risk entirely.

## Use

Ask your agent things like:

- "Set up my school" (once, before anything else: runs `study-setup`)
- "Prepare me for the EE4218 quiz 2. Here are the slides in `resources/`."
- "Build a cold mock for the final."
- "Grade my attempt" (paste the mock's exported answer block, attach scans of handwritten work)
- "What do students on RedNote say about the NTU EE4218 final?"

The loop, in short:

```text
1 sync sources → 2 intel (past papers, lecturer remarks, peers, RedNote) → 3 light primer
→ 5 cold mock (answer-free HTML + separate key + checker) → 6 grade → 7 retrain every mistake → repeat 5–7
→ 8 fold the real gaps back into the notes
```

Files land in `<course>/quizzes/<assessment>/`. Your project's own `AGENTS.md`, `CLAUDE.md` or `STATUS.md` overrides the defaults.

## What's inside

```text
skills/quiz-prep/
  SKILL.md                    the loop (steps 1–8 + final-exam protocol)
  references/html-pages.md    rules for primer/mock pages: citations, offline maths, Safari, progress saving
  templates/                  intel.md, mistakes.md, mock.html (timer, autosave, export, citation pop-ups),
                              mock-key.md (key + rubric), check.py (recomputes keys, checks citations)
  scripts/                    run-checkers.sh, render-pdf-pages.swift (macOS), vendor-katex.sh
skills/study-setup/
  SKILL.md                    the interview, collect levels (auto / ask / manual / none)
  templates/study-sources.md  the profile the other skills read
skills/rednote/
  SKILL.md                    MCP route + browser route, write-up format, trust rules
  references/                 mcp-setup.md, mcp.example.json
```

Requirements: `python3` for the checkers. The PDF renderer needs macOS (`swift`); on Linux use `pdftoppm`. `vendor-katex.sh` needs `curl`, and the RedNote MCP needs Node.js (`npx`).

## 中文简介

三个开箱即用的 agent 技能，适用于 Claude Code、Codex 及其他 agent：`study-setup` 是首次使用时的设置问答，登记你的学校、各类资料在哪（网课平台、录播、往年卷、群聊、小红书），以及每类资料能否自动收集（自动 / 每次先问 / 只能手动 / 不用），结果写进 `study-sources.md`，另外两个技能都按它执行；`quiz-prep` 负责完整的备考流程（同步资料 → 收集往年考题情报 → 简短预习 → 无答案模拟卷 → 批改 → 逐题错题重练 → 写回笔记），`rednote` 负责只读检索小红书上的考试回忆和经验帖，并标注可信度。安装：`git clone` 后运行 `./install.sh`。小红书 MCP 的配置见 `skills/rednote/references/mcp-setup.md`。

所有小红书和学生回忆的内容一律标注为**非官方**。日期、地点、评分规则请以官方公告为准。

**账号风险提醒**：小红书限制自动化访问和内容抓取。MCP 和浏览器两种自动化方式用的都是你自己登录的账号，可能被小红书限流、限制功能甚至封号。`rednote` 会在自动搜索前先征得你的同意，一旦出现验证码或「异常」提示就立即停止。最稳妥的是手动方式：你自己搜，把帖子内容或截图贴给 agent，由它整理。

## License

MIT
