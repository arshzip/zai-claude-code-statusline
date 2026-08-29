# claude-code-statusline

A statusline for [Claude Code](https://claude.com/claude-code) that shows your prompt cache hit rate and how much of your z.ai coding plan hourly limit you've burned through.

```
⚡ 98% cache · 13% hourly · resets in 4h07m
```

- **Cache hit rate** — token-weighted, computed live from the session transcript (`Σ cache_read / Σ total input`). Subagent calls are excluded.
- **Hourly limit** — read from the same quota endpoint the ZCode desktop app uses, cached for 60s. Green under 60%, yellow under 85%, red after that.

If your `ANTHROPIC_BASE_URL` isn't z.ai, the script prints nothing and Claude Code falls back to the default statusline.

## Setup

Requirements: macOS, Python 3 (ships with the dev tools).

```bash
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
