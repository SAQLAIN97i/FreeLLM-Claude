#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f .env ]]; then echo 'Create .env from .env.example and set OPENCODE_PASSWORD.' >&2; exit 1; fi
if ! grep -Eq '^OPENCODE_PASSWORD=.{20,}$' .env; then echo 'OPENCODE_PASSWORD must be at least 20 characters.' >&2; exit 1; fi
docker compose --profile server up -d --build opencode
echo 'OpenCode is bound to host loopback. Use SSH forwarding/private networking for remote access.'
docker compose logs -f opencode
