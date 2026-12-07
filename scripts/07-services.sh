#!/usr/bin/env bash
# System services and the greetd login screen.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

info "Enabling system services"
sudo systemctl enable NetworkManager.service bluetooth.service docker.service \
  power-profiles-daemon.service fstrim.timer

info "Configuring greetd + tuigreet -> Hyprland (via uwsm)"
sudo tee /etc/greetd/config.toml >/dev/null <<'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --asterisks --greeting 'Welcome back' --cmd 'uwsm start hyprland.desktop'"
user = "greeter"
EOF
# --force replaces any other display manager that is enabled.
sudo systemctl enable --force greetd.service

info "Enabling user services"
systemctl --user enable hyprpolkitagent.service || warn "Enable hyprpolkitagent after first login"
