#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

for cmd in docker; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing required command: $cmd (install Docker Engine and Compose plugin first)." >&2
    exit 1
  }
done
docker compose version >/dev/null
docker info >/dev/null 2>&1 || {
  echo "Docker daemon is not reachable. Start Docker and run this script again." >&2
  exit 1
}

if [[ ! -f .env ]]; then
  if command -v openssl >/dev/null 2>&1; then
    password="$(openssl rand -hex 32)"
  else
    password="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"
  fi
  umask 077
  printf 'OPENCODE_PASSWORD=%s\nOPENCODE_PORT=4096\n' "$password" > .env
  echo "Created .env with a random OpenCode password (kept local; do not share it)."
fi

if ! grep -Eq '^MAUSBOT_BRIDGE_TOKEN=.{32,}
  echo "Set OPENCODE_PASSWORD to at least 20 characters in .env, then rerun." >&2
  exit 1
fi

echo "Building and starting the OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy at http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
    break
  fi
  if [[ "$state" == "unhealthy" ]]; then
    docker compose --profile server logs --tail=100 opencode
    echo "OpenCode health check failed." >&2
    exit 1
  fi
  sleep 2
done
if [[ "$healthy" != true ]]; then
  docker compose --profile server logs --tail=100 opencode
  echo "OpenCode did not become healthy within 120 seconds." >&2
  exit 1
fi

./scripts/verify-runtime.sh --server-only

echo
echo "Opening the agent workspace. Run 'hermes setup' inside to configure a model provider."
docker compose --profile shell run --rm agent bash
 .env; then
  if command -v openssl >/dev/null 2>&1; then
    bridge_token="$(openssl rand -hex 32)"
  else
    bridge_token="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"
  fi
  printf 'MAUSBOT_BRIDGE_TOKEN=%s\\n' "$bridge_token" >> .env
  chmod 600 .env
  echo "Generated a private MausBot bridge token in .env."
fi

if ! grep -Eq '^OPENCODE_PASSWORD=.{20,}
  echo "Set OPENCODE_PASSWORD to at least 20 characters in .env, then rerun." >&2
  exit 1
fi

echo "Building and starting the OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy at http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
    break
  fi
  if [[ "$state" == "unhealthy" ]]; then
    docker compose --profile server logs --tail=100 opencode
    echo "OpenCode health check failed." >&2
    exit 1
  fi
  sleep 2
done
if [[ "$healthy" != true ]]; then
  docker compose --profile server logs --tail=100 opencode
  echo "OpenCode did not become healthy within 120 seconds." >&2
  exit 1
fi

./scripts/verify-runtime.sh --server-only

echo
echo "Opening the agent workspace. Run 'hermes setup' inside to configure a model provider."
docker compose --profile shell run --rm agent bash
 .env; then
  echo "Set OPENCODE_PASSWORD to at least 20 characters in .env, then rerun." >&2
  exit 1
fi

echo "Building and starting the OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy at http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
    break
  fi
  if [[ "$state" == "unhealthy" ]]; then
    docker compose --profile server logs --tail=100 opencode
    echo "OpenCode health check failed." >&2
    exit 1
  fi
  sleep 2
done
if [[ "$healthy" != true ]]; then
  docker compose --profile server logs --tail=100 opencode
  echo "OpenCode did not become healthy within 120 seconds." >&2
  exit 1
fi

./scripts/verify-runtime.sh --server-only

echo
echo "Opening the agent workspace. Run 'hermes setup' inside to configure a model provider."
docker compose --profile shell run --rm agent bash
