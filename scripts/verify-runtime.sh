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

echo "== Free Claude Code proxy =="
fcc_health="$(docker compose --profile fcc ps --format '{{.Health}}' free-claude-code)"
[[ "$fcc_health" == "healthy" ]] || { echo "Free Claude Code proxy is not healthy: $fcc_health" >&2; docker compose --profile fcc logs --tail=80 free-claude-code; exit 1; }
docker compose --profile fcc exec -T free-claude-code python -c 'import urllib.request; urllib.request.urlopen("http://127.0.0.1:8082/openapi.json", timeout=5)'
docker compose --profile fcc exec -T free-claude-code python -c '
import urllib.error, urllib.request
r = urllib.request.Request("http://127.0.0.1:8082/v1/messages", data=b"{}", headers={"Content-Type":"application/json"}, method="POST")
try:
    urllib.request.urlopen(r, timeout=5)
except urllib.error.HTTPError as e:
    assert e.code == 401, e.code
else:
    raise SystemExit("FCC accepted an unauthenticated generation request")
'
echo "FCC health and unauthenticated-request rejection passed."

echo "== MausBot bridge =="
bridge_health="$(docker compose --profile bridge ps --format '{{.Health}}' mausbot-bridge)"
[[ "$bridge_health" == "healthy" ]] || { echo "MausBot bridge is not healthy: $bridge_health" >&2; docker compose --profile bridge logs --tail=80 mausbot-bridge; exit 1; }
docker compose --profile bridge exec -T mausbot-bridge python -c 'import urllib.request; urllib.request.urlopen("http://127.0.0.1:8787/health", timeout=5)'
echo "MausBot bridge health check passed."

if [[ "$server_only" == false ]]; then
  echo "== OpenCode server status =="
  docker compose --profile server ps
  health="$(docker compose --profile server ps --format '{{.Health}}' opencode)"
  [[ "$health" == "healthy" ]] || { echo "OpenCode container is not healthy: $health" >&2; exit 1; }
  docker compose --profile server exec -T opencode opencode --version
  docker compose --profile server exec -T opencode sh -lc 'curl --fail --silent --show-error --user "opencode:$OPENCODE_PASSWORD" http://127.0.0.1:4096/api/info >/dev/null'
  docker compose --profile server exec -T opencode sh -lc 'test "$OPENCODE_CONFIG" = /etc/opencode/fcc.json && test "$ANTHROPIC_BASE_URL" = http://free-claude-code:8082'
  echo "Authenticated OpenCode API and FCC provider configuration checks passed."
  echo "Use the local server at http://127.0.0.1:4096 (or your configured OPENCODE_PORT)."
fi

# Ollama is optional; validate it only when the profile has been started.
ollama_state="$(docker compose --profile ollama ps --format '{{.Health}}' ollama 2>/dev/null || true)"
if [[ -n "$ollama_state" ]]; then
  [[ "$ollama_state" == "healthy" ]] || { echo "Ollama is running but not healthy: $ollama_state" >&2; docker compose --profile ollama logs --tail=80 ollama; exit 1; }
  docker compose --profile ollama exec -T ollama ollama list
  echo "Optional Ollama service health check passed."
fi
