#!/usr/bin/env bash
# Samba: share ~/public on the local network.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

info "Installing samba"
paru -S --needed --noconfirm samba

mkdir -p "$HOME/public"

info "Writing /etc/samba/smb.conf"
sudo mkdir -p /etc/samba
sed -e "s|@USER@|$USER|g" -e "s|@HOME@|$HOME|g" "$REPO_DIR/system/samba/smb.conf" \
  | sudo tee /etc/samba/smb.conf >/dev/null
testparm -s /etc/samba/smb.conf >/dev/null

# Samba keeps its own password database, separate from the login password.
if ! sudo pdbedit -L 2>/dev/null | grep -q "^$USER:"; then
  info "Set a Samba password for $USER"
  sudo smbpasswd -a "$USER"
fi

info "Enabling smb and nmb"
sudo systemctl enable --now smb.service nmb.service
sudo systemctl restart smb.service nmb.service
