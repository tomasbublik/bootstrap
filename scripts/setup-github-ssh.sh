#!/usr/bin/env bash
set -euo pipefail

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [[ ! -f "$HOME/.ssh/id_rsa" ]]; then
  echo "Creating personal GitHub key: ~/.ssh/id_rsa"
  ssh-keygen -t rsa -b 4096 -C "tomasbublik-personal" -f "$HOME/.ssh/id_rsa"
fi

ssh-add --apple-use-keychain "$HOME/.ssh/id_rsa" || true

cat > "$HOME/.ssh/config" <<'CONFIG'
Host github-personal
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_rsa
  IdentitiesOnly yes
  AddKeysToAgent yes
  UseKeychain yes

Host *
  AddKeysToAgent yes
  UseKeychain yes
CONFIG
chmod 600 "$HOME/.ssh/config"

echo "Personal public key copied to clipboard. Add it to personal GitHub account."
pbcopy < "$HOME/.ssh/id_rsa.pub"
echo "Then run: ssh -T git@github-personal"
