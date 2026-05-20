#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_PREFIX="[mac-bootstrap]"

info() { printf "\033[1;34m%s\033[0m %s\n" "$LOG_PREFIX" "$*"; }
warn() { printf "\033[1;33m%s\033[0m %s\n" "$LOG_PREFIX" "$*"; }
err()  { printf "\033[1;31m%s\033[0m %s\n" "$LOG_PREFIX" "$*" >&2; }

require_macos() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    err "This bootstrap is intended for macOS only."
    exit 1
  fi
}

install_xcode_clt() {
  if xcode-select -p >/dev/null 2>&1; then
    info "Xcode Command Line Tools already installed."
  else
    info "Installing Xcode Command Line Tools..."
    xcode-select --install || true
    warn "Finish the Xcode Command Line Tools installer, then rerun ./install.sh."
    exit 0
  fi
}

install_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    info "Homebrew already installed: $(brew --version | head -n1)"
  else
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_brew_bundle() {
  info "Installing packages from Brewfile..."
  brew update
  brew bundle --file "$ROOT_DIR/Brewfile"
}

setup_dotfiles() {
  info "Installing dotfile templates. Existing files are backed up with .bak timestamp."
  local stamp
  stamp="$(date +%Y%m%d%H%M%S)"

  for file in zshrc gitconfig gitignore_global; do
    local src="$ROOT_DIR/dotfiles/$file"
    local dest="$HOME/.$file"
    if [[ -f "$src" ]]; then
      if [[ -f "$dest" && ! -L "$dest" ]]; then
        cp "$dest" "$dest.bak.$stamp"
      fi
      cp "$src" "$dest"
    fi
  done

  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  if [[ -f "$ROOT_DIR/ssh/config.example" && ! -f "$HOME/.ssh/config" ]]; then
    cp "$ROOT_DIR/ssh/config.example" "$HOME/.ssh/config"
    chmod 600 "$HOME/.ssh/config"
    warn "Created ~/.ssh/config from template. Review keys/aliases before using GitHub SSH."
  fi
}

setup_jvm() {
  if command -v jenv >/dev/null 2>&1; then
    info "Registering installed JDKs with jenv..."
    export PATH="$HOME/.jenv/bin:$HOME/.jenv/shims:$PATH"
    eval "$(jenv init -)" || true
    for jdk in /Library/Java/JavaVirtualMachines/*.jdk/Contents/Home; do
      [[ -d "$jdk" ]] && jenv add "$jdk" || true
    done
    local brew_prefix
    brew_prefix="$(brew --prefix 2>/dev/null || echo /opt/homebrew)"
    for jdk in "$brew_prefix"/opt/openjdk@*/libexec/openjdk.jdk/Contents/Home \
               "$brew_prefix"/opt/openjdk/libexec/openjdk.jdk/Contents/Home; do
      [[ -d "$jdk" ]] && jenv add "$jdk" || true
    done
    jenv enable-plugin export || true
    jenv rehash || true
    local v17
    v17="$(jenv versions --bare 2>/dev/null | grep -E '^(openjdk64-)?17(\.|$)' | head -n1 || true)"
    if [[ -n "$v17" ]]; then
      jenv global "$v17" || true
    fi
  fi
}

setup_node() {
  if command -v fnm >/dev/null 2>&1; then
    info "Installing Node LTS via fnm..."
    eval "$(fnm env --shell bash)" || true
    fnm install --lts || true
    fnm default lts-latest || true
  fi
}

setup_ai_tools() {
  info "Installing AI CLI tools that are not handled by Homebrew casks where needed..."
  if command -v npm >/dev/null 2>&1; then
    npm install -g @anthropic-ai/claude-code || warn "Claude Code npm install failed; try: npm install -g @anthropic-ai/claude-code"
    # Codex and Gemini are installed by Brewfile, but npm fallback is useful if brew formulas change.
    command -v codex >/dev/null 2>&1 || npm install -g @openai/codex || true
    command -v gemini >/dev/null 2>&1 || npm install -g @google/gemini-cli || true
  else
    warn "npm not available yet. Reopen terminal and run scripts/install-ai-cli.sh if needed."
  fi
}

setup_git() {
  info "Configuring default Git settings. Edit ~/.gitconfig afterwards for name/email."
  git config --global init.defaultBranch main || true
  git config --global pull.rebase false || true
  git config --global fetch.prune true || true
  [[ -f "$HOME/.gitignore_global" ]] && git config --global core.excludesfile "$HOME/.gitignore_global" || true

  local brew_prefix
  brew_prefix="$(brew --prefix 2>/dev/null || echo /opt/homebrew)"
  if [[ -f "$brew_prefix/opt/git/etc/bash_completion.d/git-completion.bash" ]]; then
    info "Linking git completion scripts into ~/.zsh/"
    mkdir -p "$HOME/.zsh"
    ln -sf "$brew_prefix/opt/git/etc/bash_completion.d/git-completion.bash" "$HOME/.zsh/git-completion.bash"
    ln -sf "$brew_prefix/opt/git/etc/bash_completion.d/git-prompt.sh" "$HOME/.zsh/git-prompt.sh"
  fi
}

main() {
  require_macos
  install_xcode_clt
  install_homebrew
  install_brew_bundle
  setup_dotfiles
  setup_jvm
  setup_node
  setup_ai_tools
  setup_git

  info "Done. Open a new terminal window, then run: scripts/doctor.sh"
}

main "$@"
