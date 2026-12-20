#!/usr/bin/env bash
# Optional extras, installed only because the user asked for them: Remotion, HyperFrames, yt-dlp.
# Run after scripts/setup-cloud.sh. Idempotent and non-interactive. Contains no secrets.
# CLIs are installed globally, outside the repository, so no node_modules ends up in Git.
set -euo pipefail

if ! command -v remotion >/dev/null 2>&1; then
  npm install -g --silent remotion @remotion/cli
fi

if ! command -v hyperframes >/dev/null 2>&1; then
  npm install -g --silent hyperframes
fi

if ! command -v yt-dlp >/dev/null 2>&1; then
  python3 -m pip install --quiet yt-dlp
fi

echo "remotion:    $(remotion versions 2>&1 | head -3 | tr '\n' ' ')"
echo "hyperframes: $(hyperframes --version 2>&1 | head -1)"
echo "yt-dlp:      $(yt-dlp --version 2>&1 | head -1)"
