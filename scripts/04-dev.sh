#!/usr/bin/env bash
# Python, Rust, Clojure, Docker, VS Code.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

install_list dev
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# --- Rust -------------------------------------------------------------------
info "Rust toolchain"
rustup default stable
rustup component add rust-analyzer clippy rustfmt rust-src

# --- Python -----------------------------------------------------------------
info "Python via uv"
uv python install
for tool in ruff basedpyright ipython pre-commit; do
  uv tool install "$tool" || warn "uv tool install $tool failed"
done

# --- Clojure ----------------------------------------------------------------
info "Clojure: downloading core deps"
clojure -M -e '(println "Clojure" (clojure-version) "ready")' || warn "Clojure warm-up failed"

# --- Docker -----------------------------------------------------------------
if ! id -nG "$USER" | grep -qw docker; then
  info "Adding $USER to the docker group (takes effect after re-login)"
  sudo usermod -aG docker "$USER"
fi

# --- VS Code extensions ------------------------------------------------------
if command -v code >/dev/null; then
  info "VS Code extensions"
  while read -r ext; do
    code --install-extension "$ext" --force >/dev/null || warn "Extension $ext failed"
  done < <(read_list "$REPO_DIR/packages/vscode-extensions.txt")
fi
