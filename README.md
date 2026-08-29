# zai-claude-code-statusline

A statusline for using [Claude Code](https://claude.com/claude-code) with z.ai's Coding Plan that shows your prompt cache hit rate and hourly usage quota.

<img width="321" height="42" alt="Screenshot 2026-08-29 at 12 24 19 PM" src="https://github.com/user-attachments/assets/3b9da4b3-f776-4c57-bd15-dcec4c775859" />
<br/> 


- **Cache hit rate** — token-weighted, computed live from the session transcript (`Σ cache_read / Σ total input`). Subagent calls are excluded.
- **Hourly limit** — read from the same quota endpoint the ZCode desktop app uses, cached for 60s. Green under 60%, yellow under 85%, red after that.

If your `ANTHROPIC_BASE_URL` isn't z.ai, the script prints nothing and Claude Code falls back to the default statusline.

## Setup

Requirements: macOS, Python 3 (ships with the dev tools).

```bash
![Uploading Screenshot 2026-08-29 at 12.24.05 PM.png…]()

git clone https://github.com/arshzip/claude-code-statusline.git ~/.claude/statusline-claude-code
chmod +x ~/.claude/statusline-claude-code/statusline.sh
```

Then add to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline-claude-code/statusline.sh"
  }
}
```

The script reads `ANTHROPIC_AUTH_TOKEN` from the same file, so it works out of the box with a z.ai API key. Restart Claude Code and you're done.

## License

MIT
