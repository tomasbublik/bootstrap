#!/usr/bin/env bash
set -euo pipefail

check() {
  local name="$1" cmd="$2"
  printf "%-24s" "$name"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "OK"
  else
    echo "MISSING/FAIL"
  fi
}

echo "mac-bootstrap doctor"
echo "===================="
check "Homebrew" "command -v brew"
check "Git" "command -v git"
check "GitHub CLI" "command -v gh"
check "Java" "command -v java"
check "jenv" "command -v jenv"
check "Node" "command -v node"
check "npm" "command -v npm"
check "fnm" "command -v fnm"
check "Python" "command -v python3"
check "uv" "command -v uv"
check "Docker" "command -v docker"
check "Claude Code" "command -v claude"
check "Codex" "command -v codex"
check "Gemini CLI" "command -v gemini"
check "Ollama" "command -v ollama"

echo
echo "Java:"
java -version 2>&1 || true
echo
echo "jenv versions:"
jenv versions || true
echo
echo "Node:"
node -v 2>/dev/null || true
npm -v 2>/dev/null || true
echo
echo "Git remotes SSH aliases test:"
echo "  ssh -T git@github-personal"
