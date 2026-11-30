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

cat <<'MSG'

By hand, in this order:
1. Tailscale: open it, sign in. Then `tailscale serve --bg ~/cerebro/artifacts` (tailnet only, never Funnel).
2. 1Password: sign in, then enable the CLI integration in its settings.
3. Git identity "Claude (mini)": new SSH key, add it to GitLab, `glab auth login` with the mini's token.
4. `claude` (log in), Claude app, T3 Code, OpenBot (download from its site).
5. System Settings > General > Login Items: add T3 Code, Claude, OpenBot, Tailscale.
6. Keep FileVault on, no automatic login. After a reboot, type the password once on the TV:
   that unlocks the disk and logs in, the Login Items start. Planned reboot: `sudo fdesetup authrestart`.
   A keyboard with a USB receiver works on that screen (the Mac sees a USB keyboard).
7. SSH, keys only (ed25519):
   a. Mini: System Settings > General > Sharing > Remote Login on.
   b. MacBook, if ~/.ssh/id_ed25519 does not exist yet: ssh-keygen -t ed25519
   c. MacBook: ssh-copy-id -i ~/.ssh/id_ed25519.pub <user>@<mini>   (Tailscale name or local IP)
   d. MacBook: ssh <user>@<mini> logs in without a password? Only then, on the mini:
      printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' | sudo tee /etc/ssh/sshd_config.d/100-keys-only.conf
   e. MacBook: ssh -o PubkeyAuthentication=no <user>@<mini> must now be refused.
MSG
