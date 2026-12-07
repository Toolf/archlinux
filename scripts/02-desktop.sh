#!/usr/bin/env bash
# Hyprland desktop, apps, fonts and theme packages.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

install_list desktop
fc-cache -f >/dev/null
