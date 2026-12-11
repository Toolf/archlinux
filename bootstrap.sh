#!/usr/bin/env bash
# One-shot setup for a fresh Arch Linux install.
#   bash bootstrap.sh              # run every step
#   bash bootstrap.sh 05-dotfiles  # run selected steps only
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR
# shellcheck source=scripts/lib.sh
source "$REPO_DIR/scripts/lib.sh"

steps=(00-preflight 01-base 02-desktop 03-shell 04-dev 05-dotfiles 06-theme 07-services 08-samba)
if [[ $# -gt 0 ]]; then
  steps=("$@")
fi

# Ask for the sudo password once and keep it alive while we run.
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &

for step in "${steps[@]}"; do
  section "$step"
  bash "$REPO_DIR/scripts/$step.sh"
done

section "Done"
if [[ -s "$REPO_DIR/failed-packages.log" ]]; then
  warn "Some packages failed to install, see failed-packages.log"
fi
info "Reboot to log in to Hyprland:  sudo reboot"
