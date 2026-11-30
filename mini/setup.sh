#!/usr/bin/env bash
# Mac mini setup. Safe to rerun. Usage: CEREBRO_REMOTE=<git url> ./mini/setup.sh
set -euo pipefail
cd "$(dirname "$0")"

xcode-select -p >/dev/null 2>&1 || { xcode-select --install; read -rp "Press enter once the Xcode tools are installed. "; }

if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file Brewfile

# Always on: never sleep, screen off after 10 min, wake on network, restart after a power cut or a freeze.
sudo pmset -a sleep 0 disksleep 0 displaysleep 10 powernap 0 womp 1 autorestart 1 tcpkeepalive 1
sudo systemsetup -setrestartfreeze on >/dev/null

# Node LTS through nvm, like the MacBook
export NVM_DIR="$HOME/.nvm"; mkdir -p "$NVM_DIR"
set +u  # nvm breaks under set -u
source "$(brew --prefix nvm)/nvm.sh"
nvm install --lts
set -u

# cerebro: same path as the MacBook
if [ ! -d ~/cerebro ] && [ -n "${CEREBRO_REMOTE:-}" ]; then git clone "$CEREBRO_REMOTE" ~/cerebro; fi
if [ -d ~/cerebro ]; then
  mkdir -p ~/Sites && ln -sfn ~/cerebro ~/Sites/cerebro
  ~/cerebro/install.sh
fi

echo "Done. Next steps: mini/README.md (from step 3 on)."
