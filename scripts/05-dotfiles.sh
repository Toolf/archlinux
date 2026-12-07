#!/usr/bin/env bash
# Symlink dotfiles/<package>/ into $HOME with GNU stow.
# Existing files that would be replaced are moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
cd "$REPO_DIR/dotfiles"

for pkg in */; do
  pkg="${pkg%/}"
  while IFS= read -r -d '' file; do
    rel="${file#"$pkg"/}"
    target="$HOME/$rel"
    if [[ -e "$target" && ! -L "$target" ]]; then
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$target" "$backup/$rel"
      info "Backed up ~/$rel"
    fi
  done < <(find "$pkg" -type f -print0)

  stow --restow --no-folding --target="$HOME" "$pkg"
  info "Linked $pkg"
done

# Per-machine git identity, kept out of the repo.
if [[ ! -f "$HOME/.gitconfig.local" ]]; then
  read -rp "Git user.name: " git_name
  read -rp "Git user.email: " git_email
  printf '[user]\n\tname = %s\n\temail = %s\n' "$git_name" "$git_email" > "$HOME/.gitconfig.local"
fi
