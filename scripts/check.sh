#!/usr/bin/env bash
set -euo pipefail

echo '== OS =='
sed -n '1,6p' /etc/os-release

for cmd in bash git python3 curl hermes opencode claude; do
  command -v "$cmd" >/dev/null || {
    echo "MISSING: $cmd" >&2
    exit 1
  }
done

echo '== Hermes CLI =='
hermes --version

echo '== OpenCode CLI =='
opencode --version

echo '== Claude Code CLI =='
claude --version

echo '== Supporting tools =='
git --version
python3 --version
curl --version | head -n 1

echo 'CLI checks passed. Provider authentication and model inference have not been tested.'
