#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f .env ]]; then
  echo "Run ./scripts/setup.sh first to create private runtime settings." >&2
  exit 1
fi
set -a
# shellcheck disable=SC1091
source .env
set +a
model="${OLLAMA_MODEL:-qwen2.5:3b}"
echo "Starting optional Ollama service..."
docker compose --profile ollama --profile fcc up -d ollama free-claude-code
healthy=false
for _ in $(seq 1 90); do
  state="$(docker compose --profile ollama --profile fcc ps --format '{{.Health}}' ollama 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then healthy=true; break; fi
  sleep 2
done
if [[ "$healthy" != true ]]; then
  docker compose --profile ollama --profile fcc logs --tail=100 ollama
  echo "Ollama did not become healthy." >&2
  exit 1
fi
echo "Pulling local model: $model"
docker compose --profile ollama --profile fcc exec -T ollama ollama pull "$model"
echo "Ollama is ready. API: http://127.0.0.1:${OLLAMA_PORT:-11434}"
echo "FCC is also running and can be configured to use the Ollama provider in its Admin UI."
echo "To connect the agent shell: docker compose --profile ollama --profile fcc --profile shell run --rm agent bash"
