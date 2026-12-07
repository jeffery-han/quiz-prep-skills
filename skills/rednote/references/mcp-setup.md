# rednote-mcp setup

The MCP route uses the npm package [`rednote-mcp`](https://www.npmjs.com/package/rednote-mcp) (Playwright-driven). Tools: `search_notes`, `get_note_content`, `get_note_comments`, `login`.

> **Account risk.** This server drives RedNote automatically with your login cookie. RedNote restricts automated access, so the account you log in with can be rate-limited, restricted or banned. Read "Platform risk" in `../SKILL.md` before installing. The manual route (you search, the agent writes up) carries no such risk.

## 1. One-time install

```sh
npx -y playwright install chromium      # browser the server drives
npx -y rednote-mcp init 180             # opens a window: log in (QR scan) within 180 s
```

`init` saves the login cookie to `~/.mcp/rednote/cookies.json`. Cookies expire: re-run `init` when tools start failing on auth.

## 2. Register the server with your agent

The config is in `mcp.example.json` beside this file. Three traps it already avoids:

- **`--stdio` is required.** Without it the server prints its CLI help and exits; the agent sees a dead server.
- **Use the npm package**, not `github:ifuryst/rednote-mcp`: the GitHub source has no built `dist/`, so its `rednote-mcp` binary is "command not found".
- **Give `npx` an absolute path and a `PATH`.** GUI-launched agents often do not inherit your shell `PATH` (on macOS with Homebrew, `/opt/homebrew/bin` is missing). Find yours with `command -v npx`.

| Agent | Where it goes |
|---|---|
| Claude Code | `claude mcp add rednote --scope user -e PATH="$PATH" -- "$(command -v npx)" -y rednote-mcp --stdio` |
| Claude Desktop / Cursor / most MCP clients | merge `mcp.example.json` into the client's `mcpServers` config |
| Codex CLI | `~/.codex/config.toml`: `[mcp_servers.rednote]` `command = "/opt/homebrew/bin/npx"` `args = ["-y", "rednote-mcp", "--stdio"]` `env = { PATH = "/opt/homebrew/bin:/usr/bin:/bin" }` |

## 3. Check it

Ask the agent to call `search_notes` with keyword `测试`. Results mean it works. An auth error means: re-run `init`. No tools listed means: check `--stdio` and the `npx` path.

If the MCP route stays broken, the skill falls back to the browser route.
