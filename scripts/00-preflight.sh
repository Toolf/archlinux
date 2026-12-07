#!/usr/bin/env bash
# Sanity checks before touching the system.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

[[ -f /etc/arch-release ]] || { warn "This setup targets Arch Linux."; exit 1; }
[[ $EUID -ne 0 ]] || { warn "Run as your normal user, not root."; exit 1; }
command -v sudo >/dev/null || { warn "sudo is missing: pacman -S sudo"; exit 1; }

if ! curl -fsS --max-time 10 https://archlinux.org >/dev/null; then
  warn "No internet connection. Connect with: nmtui"
  exit 1
fi

if lspci 2>/dev/null | grep -qiE 'vga.*(amd|ati|radeon)'; then
  info "AMD Radeon GPU detected"
else
  warn "No AMD GPU detected: the AMD driver packages will still be installed"
fi

info "Preflight OK"
