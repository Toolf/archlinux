#!/usr/bin/env bash
# pacman tweaks, AUR helper, drivers, audio, network, Btrfs snapshots.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

info "Tuning pacman.conf (color, parallel downloads)"
sudo sed -i -E \
  -e 's/^#?Color$/Color/' \
  -e 's/^#?ParallelDownloads.*/ParallelDownloads = 10/' \
  /etc/pacman.conf
grep -q '^ILoveCandy' /etc/pacman.conf || sudo sed -i '/^Color$/a ILoveCandy' /etc/pacman.conf

info "Updating system"
sudo pacman -Syu --needed --noconfirm base-devel git

if ! command -v paru >/dev/null; then
  info "Installing paru (AUR helper)"
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
  (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi

# CPU microcode
if grep -q AuthenticAMD /proc/cpuinfo; then
  paru -S --needed --noconfirm amd-ucode
elif grep -q GenuineIntel /proc/cpuinfo; then
  paru -S --needed --noconfirm intel-ucode
fi

install_list base

# Btrfs snapshots with snapper (snap-pac adds one before and after each pacman run).
if [[ "$(findmnt -no FSTYPE /)" == "btrfs" && ! -f /etc/snapper/configs/root ]]; then
  info "Configuring snapper for /"
  if mountpoint -q /.snapshots; then
    # archinstall already made an @.snapshots subvolume: let snapper take it over.
    sudo umount /.snapshots
    sudo rmdir /.snapshots
    sudo snapper -c root create-config /
    sudo btrfs subvolume delete /.snapshots
    sudo mkdir /.snapshots
    sudo mount -a
  else
    sudo snapper -c root create-config /
  fi
  sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
fi
