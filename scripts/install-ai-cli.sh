#!/usr/bin/env bash
set -euo pipefail

if ! command -v npm >/dev/null 2>&1; then
  echo "npm not found. Install Node first, e.g. brew install node or fnm install --lts."
  exit 1
fi

npm install -g @anthropic-ai/claude-code
npm install -g @openai/codex
npm install -g @google/gemini-cli

echo "Run these to authenticate:"
echo "  claude"
echo "  codex"
echo "  gemini"
