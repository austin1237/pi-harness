# pi-coding-agent — Docker Compose harness

Sandboxed runner for [`@mariozechner/pi-coding-agent`](https://github.com/badlogic/pi-mono/tree/main/packages/coding-agent).

## What this gives you

- **pi** running in a Node 22 container with your current directory mounted at `/workspace`
- Persistent `~/.pi` (config, sessions, installed packages) via a named volume
- Multi-provider support — drop API keys into `.env` and pi picks them up
- **Restricted egress**: the pi container has no direct internet. All HTTP(S) is forced through a tinyproxy sidecar that only allows hostnames listed in `proxy/allowlist.txt`

## Quick start

```bash
cp .env.example .env
# edit .env — fill in the API keys you actually use
# (on Linux, also set UID/GID to match `id -u` / `id -g` so file ownership is correct)

docker compose run --rm pi
```

That drops you into pi's TUI inside `/workspace`. Type your prompt, or use:
- `/login` — OAuth flow for Anthropic / OpenAI subscriptions
- `/model` (or Ctrl+L) — switch model
- `/quit` — exit

## Customizing what pi can reach

Edit `proxy/allowlist.txt`, then:

```bash
docker compose restart egress-proxy
```

Each line is a regex matched against the destination hostname. The default file allows the major LLM providers, npm, and GitHub.

## Files

| File | Purpose |
|---|---|
| `docker-compose.yml` | Service definitions |
| `.env.example` → `.env` | API keys + UID/GID |
| `proxy/tinyproxy.conf` | Proxy config (default-deny, filter on) |
| `proxy/allowlist.txt` | Allowed outbound hostnames |

## Notes

- pi is a TUI, so use `docker compose run` (not `up -d`) to get a proper terminal.
- The first run installs pi globally inside the container; subsequent runs reuse the cached install in the `pi-home` volume.
- Sessions auto-save to `/home/agent/.pi/agent/sessions/` (persistent). Resume the most recent with `pi -c`.
- Want to wipe pi's state? `docker compose down -v` removes the volumes.
