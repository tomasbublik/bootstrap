# Post-install checklist

## Manual logins

- JetBrains Toolbox / IntelliJ IDEA: sign in with JetBrains account and enable Settings Sync.
- GitHub CLI: `gh auth login`.
- Claude Desktop: sign in.
- Claude Code: run `claude` and authenticate.
- Codex CLI: run `codex` and authenticate.
- Gemini CLI: run `gemini` and authenticate.
- Docker Desktop / OrbStack: open once and finish setup.
- Notion: sign in.

## GitHub SSH

Use alias:

```bash
git clone git@github-personal:tomasbublik/advent-of-code-2025.git
```

Existing repo remote change:

```bash
git remote set-url origin git@github-personal:tomasbublik/advent-of-code-2025.git
```

## Java

```bash
jenv versions
jenv global 17                   # or whichever version is installed
jenv local 21                    # per project example
java -version
```

## IntelliJ

- Enable Settings Sync.
- Set Project SDK from `/Library/Java/JavaVirtualMachines/.../Contents/Home` or let jenv drive terminal usage.
- If terminal startup is slow/broken, Powerlevel10k is already disabled for JetBrains terminals in `.zshrc`.
