#!/usr/bin/env bash
set -euo pipefail
echo '== OS =='
cat /etc/os-release | sed -n '1,6p'
for cmd in bash git python3 node npm curl hermes opencode; do
  command -v "$cmd" >/dev/null || { echo "MISSING: $cmd" >&2; exit 1; }
done
echo '== Hermes =='
hermes --version
echo '== OpenCode =='
opencode --version
echo 'CLI checks passed. Provider authentication and model inference have not been tested.'
