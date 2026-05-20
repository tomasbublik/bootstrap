# mac-bootstrap

Bootstrap repository for a fresh Apple Silicon MacBook Pro development setup.

It installs and configures tooling for:

- Java / JVM: OpenJDK 17, OpenJDK 21, jenv
- C/C++: cmake, ninja, llvm, gcc, make
- Python: uv, pyenv, Python 3.12
- Node / npm: fnm, node, pnpm, yarn
- Git / GitHub: git, gh, GitHub SSH alias
- Terminal: iTerm2, zsh plugins, Powerlevel10k
- AI tools: Claude Desktop, Claude Code, Codex CLI, Gemini CLI, Ollama
- IDEs/apps: IntelliJ IDEA, Android Studio, VS Code, Docker, Notion, Postman, Chrome

## Quick start

```bash
git clone git@github-personal:tomasbublik/mac-bootstrap.git
cd mac-bootstrap
./install.sh
```

Or from a local copy:

```bash
cd mac-bootstrap
./install.sh
```

After installation, open a new terminal and run:

```bash
scripts/doctor.sh
```

## Important notes

### 1. Review the Brewfile first

The Brewfile contains Docker Desktop **and** OrbStack. Keep both if you want to try both, or remove one before running.

### 2. SSH keys are not included

This repo only contains SSH config templates. Private keys must never be committed.

To initialise GitHub SSH alias:

```bash
scripts/setup-github-ssh.sh
```

It creates or reuses:

- `~/.ssh/id_rsa` for personal GitHub

Alias:

```bash
ssh -T git@github-personal
```

Clone URL:

```bash
git clone git@github-personal:tomasbublik/advent-of-code-2025.git
```

### 3. Git identity

Edit these files after install:

```bash
~/.gitconfig
~/.gitconfig-personal
```

Example conditional directory is configured for:

- `~/workspace/personal/`

### 4. Java

Installed JDKs are registered in jenv automatically. Check with:

```bash
jenv versions
java -version
```

Set a global version:

```bash
jenv global corretto64-17.0.17
```

Set per project:

```bash
jenv local temurin64-21.0.8
```

### 5. AI CLIs

Official install options used in this repo:

- Claude Code: `npm install -g @anthropic-ai/claude-code`
- Codex CLI: `brew install codex` or `npm install -g @openai/codex`
- Gemini CLI: `brew install gemini-cli` or `npm install -g @google/gemini-cli`

Run each once to authenticate:

```bash
claude
codex
gemini
```

## File structure

```text
mac-bootstrap/
├── Brewfile
├── install.sh
├── README.md
├── dotfiles/
│   ├── zshrc
│   └── gitconfig
├── git/
│   └── gitconfig-personal.example
├── ssh/
│   └── config.example
├── scripts/
│   ├── doctor.sh
│   ├── install-ai-cli.sh
│   └── setup-github-ssh.sh
└── docs/
    └── post-install.md
```

## Safety

The installer backs up existing `~/.zshrc` and `~/.gitconfig` with `.bak.<timestamp>` suffix before replacing them.

It does not copy or create private SSH keys unless you explicitly run `scripts/setup-github-ssh.sh`.
