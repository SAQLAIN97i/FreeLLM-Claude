#!/usr/bin/env bash
# Explicit, billable/credit-consuming end-to-end inference check through FCC.
set -euo pipefail

base_url="${FCC_SMOKE_BASE_URL:-${ANTHROPIC_BASE_URL:-http://free-claude-code:8082}}"
token="${FCC_SMOKE_TOKEN:-${ANTHROPIC_AUTH_TOKEN:-${FCC_API_TOKEN:-}}}"
model="${FCC_SMOKE_MODEL:-}"

if [[ -z "$token" || -z "$model" ]]; then
  cat >&2 <<'EOF'
Provider inference test needs credentials and an explicitly selected model.
Set FCC_SMOKE_MODEL and FCC_SMOKE_TOKEN (or ANTHROPIC_AUTH_TOKEN / FCC_API_TOKEN).
This sends a real request and may consume provider credits.
EOF
  exit 2
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
payload="$(MODEL="$model" python3 - <<'PY'
import json, os
print(json.dumps({
  "model": os.environ["MODEL"],
  "max_tokens": 64,
  "messages": [{"role": "user", "content": "Reply with exactly: FCC inference works"}]
}))
PY
)"

status="$(curl --silent --show-error --connect-timeout 10 --max-time 120 \
  --output "$tmp" --write-out '%{http_code}' \
  -X POST "${base_url%/}/v1/messages" \
  -H "x-api-key: $token" \
  -H 'anthropic-version: 2023-06-01' \
  -H 'content-type: application/json' \
  --data "$payload")"

if [[ "$status" != 200 ]]; then
  echo "FCC inference failed with HTTP $status. Response (secrets redacted by design):" >&2
  python3 - "$tmp" <<'PY'
import json, sys
try:
    data=json.load(open(sys.argv[1]))
    print(json.dumps(data, indent=2)[:4000])
except Exception:
    print(open(sys.argv[1], errors="replace").read()[:4000])
PY
  exit 1
fi

python3 - "$tmp" "$model" <<'PY'
import json, sys
data=json.load(open(sys.argv[1]))
texts=[x.get("text","") for x in data.get("content",[]) if x.get("type")=="text"]
if not texts:
    raise SystemExit("FCC returned HTTP 200 but no text content; response shape is unexpected.")
print("FCC live inference passed.")
print("Model:", sys.argv[2])
print("Response:", " ".join(texts)[:500])
PY
