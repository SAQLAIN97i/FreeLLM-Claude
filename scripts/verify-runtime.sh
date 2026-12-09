#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
server_only=false
if [[ "${1:-}" == "--server-only" ]]; then server_only=true; fi

echo "== Docker / Compose =="
docker compose version
docker info >/dev/null

echo "== Container CLI smoke checks =="
docker compose --profile shell run --rm --no-deps agent mausbot-agent-check

if [[ "$server_only" == false ]]; then
  echo "== OpenCode server status =="
  docker compose --profile server ps
  docker compose --profile server exec -T opencode opencode --version
  echo "Use the local server at http://127.0.0.1:4096 (or your configured OPENCODE_PORT)."
fi
