#!/usr/bin/env bash
# zsh, prompt, modern CLI tools, neovim.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

install_list shell

if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/zsh" ]]; then
  info "Setting zsh as default shell"
  sudo chsh -s /usr/bin/zsh "$USER"
fi
