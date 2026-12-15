# pi-coding-agent — Docker Compose harness

Sandboxed runner for [`@mariozechner/pi-coding-agent`](https://github.com/badlogic/pi-mono/tree/main/packages/coding-agent).

## What this gives you

- **pi** running in a Node 22 container with your current directory mounted at `/workspace`
- Persistent `~/.pi` (config, sessions, installed packages) via a named volume
- Multi-provider support — drop API keys into `.env` and pi picks them up

## Quick start

```bash
cp .env.example .env
# edit .env — fill in the API keys you actually use
# (on Linux, also set UID/GID to match `id -u` / `id -g` so file ownership is correct)
# cd into the directory you want the harness to work with
 WORKSPACE_DIR="$PWD" docker compose -f path/to/pi-harness/docker-compose.yml run --rm pi
```

That drops you into pi's TUI inside `/workspace`. Type your prompt, or use:
- `/login` — OAuth flow for Anthropic / OpenAI subscriptions
- `/model` (or Ctrl+L) — switch model
- `/quit` — exit



## Files
| File | Purpose |
|---|---|
| `docker-compose.yml` | Service definitions |
| `.env.example` → `.env` | API keys + UID/GID |

## Notes

- pi is a TUI, so use `docker compose run` (not `up -d`) to get a proper terminal.
- The first run installs pi globally inside the container; subsequent runs reuse the cached install in the `pi-home` volume.
- Sessions auto-save to `/home/agent/.pi/agent/sessions/` (persistent). Resume the most recent with `pi -c`.
- Want to wipe pi's state? `docker compose down -v` removes the volumes.
