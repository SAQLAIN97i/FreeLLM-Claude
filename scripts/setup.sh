#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

command -v docker >/dev/null 2>&1 || { echo "Missing Docker. Install Docker Engine and the Compose plugin first." >&2; exit 1; }
docker compose version >/dev/null
docker info >/dev/null 2>&1 || { echo "Docker daemon is not reachable. Start Docker and retry." >&2; exit 1; }

umask 077
touch .env
chmod 600 .env
random_secret() {
  if command -v openssl >/dev/null 2>&1; then openssl rand -hex 32
  else python3 -c 'import secrets; print(secrets.token_hex(32))'
  fi
}
ensure_env() {
  local key="$1" value="$2"
  if ! grep -qE "^\${key}=" .env; then
    printf '%s=%s\n' "$key" "$value" >> .env
    echo "Generated private $key in .env."
  fi
}
ensure_env OPENCODE_PASSWORD "$(random_secret)"
ensure_env OPENCODE_PORT "4096"
ensure_env MAUSBOT_BRIDGE_TOKEN "$(random_secret)"
ensure_env MAUSBOT_BRIDGE_PORT "8787"
ensure_env FCC_PROXY_TOKEN "$(random_secret)"
ensure_env FCC_PORT "8082"
ensure_env FCC_NVIDIA_NIM_API_KEYS "[]"
ensure_env FCC_OPENROUTER_API_KEYS "[]"

grep -Eq '^OPENCODE_PASSWORD=.{20,}$' .env || { echo "OPENCODE_PASSWORD must contain at least 20 characters." >&2; exit 1; }
grep -Eq '^MAUSBOT_BRIDGE_TOKEN=.{32,}

echo "Building and starting the password-protected OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy on loopback port $(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)."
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

echo "Starting the authenticated Free Claude Code multi-provider proxy..."
docker compose --profile fcc up -d --build free-claude-code

fcc_healthy=false
for _ in $(seq 1 120); do
  state="$(docker compose --profile fcc ps --format '{{.Health}}' free-claude-code 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then fcc_healthy=true; break; fi
  if [[ "$state" == "unhealthy" ]]; then docker compose --profile fcc logs --tail=100 free-claude-code; exit 1; fi
  sleep 2
done
if [[ "$fcc_healthy" != true ]]; then docker compose --profile fcc logs --tail=100 free-claude-code; echo "Free Claude Code did not become healthy within 240 seconds." >&2; exit 1; fi

echo "Starting the authenticated MausBot task-intake bridge..."
docker compose --profile bridge up -d --build mausbot-bridge

echo "Installing ECC's compatible Hermes and OpenCode components..."
docker compose --profile shell run --rm agent /usr/local/bin/mausbot-ecc-install

./scripts/verify-runtime.sh --server-only

echo
echo "Setup complete: OpenCode server, MausBot bridge, and ECC adapters are installed."
echo "OpenCode: http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
echo "MausBot bridge: http://127.0.0.1:$(sed -n 's/^MAUSBOT_BRIDGE_PORT=//p' .env | tail -n1)"
echo "Free Claude Code proxy: http://127.0.0.1:$(sed -n 's/^FCC_PORT=//p' .env | tail -n1)"
echo "FCC requires your own provider API keys; add two keys as a JSON array in .env (see README)."
echo "Provider sign-in/model selection is still required inside Hermes/OpenCode."
 .env || { echo "MAUSBOT_BRIDGE_TOKEN must contain at least 32 characters." >&2; exit 1; }
grep -Eq '^FCC_PROXY_TOKEN=.{32,}

echo "Building and starting the password-protected OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy on loopback port $(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)."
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

echo "Starting the authenticated MausBot task-intake bridge..."
docker compose --profile bridge up -d --build mausbot-bridge

echo "Installing ECC's compatible Hermes and OpenCode components..."
docker compose --profile shell run --rm agent /usr/local/bin/mausbot-ecc-install

./scripts/verify-runtime.sh --server-only

echo
echo "Setup complete: OpenCode server, MausBot bridge, and ECC adapters are installed."
echo "OpenCode: http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
echo "MausBot bridge: http://127.0.0.1:$(sed -n 's/^MAUSBOT_BRIDGE_PORT=//p' .env | tail -n1)"
echo "Provider sign-in/model selection is still required inside Hermes/OpenCode."
 .env || { echo "FCC_PROXY_TOKEN must contain at least 32 characters." >&2; exit 1; }

echo "Building and starting the password-protected OpenCode server..."
docker compose --profile server up -d --build opencode

echo "Waiting for OpenCode health check..."
healthy=false
for _ in $(seq 1 60); do
  state="$(docker compose --profile server ps --format '{{.Health}}' opencode 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    healthy=true
    echo "OpenCode server is healthy on loopback port $(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)."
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

echo "Starting the authenticated MausBot task-intake bridge..."
docker compose --profile bridge up -d --build mausbot-bridge

echo "Installing ECC's compatible Hermes and OpenCode components..."
docker compose --profile shell run --rm agent /usr/local/bin/mausbot-ecc-install

./scripts/verify-runtime.sh --server-only

echo
echo "Setup complete: OpenCode server, MausBot bridge, and ECC adapters are installed."
echo "OpenCode: http://127.0.0.1:$(sed -n 's/^OPENCODE_PORT=//p' .env | tail -n1)"
echo "MausBot bridge: http://127.0.0.1:$(sed -n 's/^MAUSBOT_BRIDGE_PORT=//p' .env | tail -n1)"
echo "Provider sign-in/model selection is still required inside Hermes/OpenCode."
