#!/usr/bin/env bash
set -euo pipefail

ECC_REPO="${ECC_REPO:-https://github.com/affaan-m/ECC.git}"
ECC_REF="${ECC_REF:-v2.2.0}"
ECC_HOME="${ECC_HOME:-$HOME/.local/share/ecc-source}"

command -v git >/dev/null 2>&1 || { echo "git is required." >&2; exit 1; }
command -v node >/dev/null 2>&1 || { echo "Node.js is required for ECC's OpenCode build." >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "npm is required for ECC's OpenCode build." >&2; exit 1; }

mkdir -p "$(dirname "$ECC_HOME")"
if [[ -d "$ECC_HOME/.git" ]]; then
  git -C "$ECC_HOME" fetch --depth 1 origin "refs/tags/$ECC_REF:refs/tags/$ECC_REF"
else
  git clone --depth 1 --branch "$ECC_REF" "$ECC_REPO" "$ECC_HOME"
fi
git -C "$ECC_HOME" checkout --detach "$ECC_REF"
cd "$ECC_HOME"

echo "Installing ECC Hermes adapter (minimal profile)..."
./install.sh --profile minimal --target hermes

if command -v opencode >/dev/null 2>&1; then
  echo "Building ECC's OpenCode plugin and installing its minimal adapter..."
  npm install --no-audit --no-fund
  npm run build:opencode
  ./install.sh --profile minimal --target opencode
else
  echo "OpenCode CLI not found; skipping its ECC adapter." >&2
fi

echo
echo "ECC install completed for detected supported harnesses."
echo "Pinned source: $ECC_REPO at $ECC_REF"
echo "No provider credentials or model access are configured by this installer."
