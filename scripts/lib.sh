#!/usr/bin/env bash
# Shared helpers, sourced by every step script.

REPO_DIR="${REPO_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export REPO_DIR

info()    { printf '\e[1;33m==>\e[0m %s\n' "$*"; }
warn()    { printf '\e[1;31m!! \e[0m %s\n' "$*" >&2; }
section() { printf '\n\e[1;34m### %s\e[0m\n' "$*"; }

# Print the package names in a list file: comments and blank lines stripped.
read_list() {
  sed -e 's/#.*//' "$1" | tr -s '[:space:]' '\n' | sed '/^$/d'
}

# Install packages/<name>.txt with paru, which handles repo and AUR packages.
# If the batch fails, retry one by one and log what still fails.
install_list() {
  local file="$REPO_DIR/packages/$1.txt"
  local pkgs
  mapfile -t pkgs < <(read_list "$file")
  [[ ${#pkgs[@]} -eq 0 ]] && return 0

  info "Installing ${#pkgs[@]} packages from $1.txt"
  if paru -S --needed --noconfirm "${pkgs[@]}"; then
    return 0
  fi

  warn "Batch install failed, retrying one by one"
  local failed=() p
  for p in "${pkgs[@]}"; do
    paru -S --needed --noconfirm "$p" || failed+=("$p")
  done
  if [[ ${#failed[@]} -gt 0 ]]; then
    warn "Failed: ${failed[*]}"
    printf '%s\n' "${failed[@]}" >> "$REPO_DIR/failed-packages.log"
  fi
}
