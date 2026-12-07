#!/usr/bin/env bash
# Gruvbox for GTK/Qt apps, cursor, icons, wallpaper, btop.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# --- Wallpaper ---------------------------------------------------------------
# Hyprland shows ~/.local/share/wallpapers/current.png, a link to $WALLPAPER below.
# Images in the repo's wallpapers/ folder are copied over. Pixel art is first doubled in size
# with nearest-neighbour scaling, so the screen-size scaling that follows keeps the pixels sharp.
WALLPAPER="moonlit-maple-shrine.png"

wall_dir="$HOME/.local/share/wallpapers"
mkdir -p "$wall_dir"
cp -u "$REPO_DIR"/wallpapers/* "$wall_dir/"

if [[ -f "$wall_dir/$WALLPAPER" ]]; then
  sharp="${WALLPAPER%.*}@2x.png"
  if [[ ! -f "$wall_dir/$sharp" || "$wall_dir/$WALLPAPER" -nt "$wall_dir/$sharp" ]]; then
    info "Upscaling $WALLPAPER (nearest-neighbour, 2x)"
    magick "$wall_dir/$WALLPAPER" -filter point -resize 200% "$wall_dir/$sharp"
  fi
  ln -sfn "$sharp" "$wall_dir/current.png"
else
  warn "$WALLPAPER not found, generating a plain Gruvbox gradient"
  magick -size 3840x2160 radial-gradient:'#504945'-'#1d2021' "$wall_dir/gruvbox-default.png"
  ln -sfn gruvbox-default.png "$wall_dir/current.png"
fi
info "Wallpaper: $(readlink "$wall_dir/current.png")"

# --- Detect installed theme names (AUR theme names vary between versions) ----
find_dir() { find "$1" -maxdepth 1 -iname "$2" -printf '%f\n' 2>/dev/null | sort | head -1; }

gtk_theme="$(find_dir /usr/share/themes 'gruvbox*dark*')"
icon_theme="$(find_dir /usr/share/icons 'gruvbox*dark*')"
cursor_theme="Bibata-Modern-Amber"
: "${gtk_theme:=Adwaita-dark}"
: "${icon_theme:=Papirus-Dark}"
[[ -d "/usr/share/icons/$cursor_theme" ]] || cursor_theme="Adwaita"
info "GTK: $gtk_theme | Icons: $icon_theme | Cursor: $cursor_theme"

# --- GTK 3 / 4 ---------------------------------------------------------------
for v in 3.0 4.0; do
  mkdir -p "$HOME/.config/gtk-$v"
  cat > "$HOME/.config/gtk-$v/settings.ini" <<EOF
[Settings]
gtk-theme-name=$gtk_theme
gtk-icon-theme-name=$icon_theme
gtk-cursor-theme-name=$cursor_theme
gtk-cursor-theme-size=24
gtk-font-name=Inter 11
gtk-application-prefer-dark-theme=1
EOF
done

{
  gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme"
  gsettings set org.gnome.desktop.interface icon-theme "$icon_theme"
  gsettings set org.gnome.desktop.interface cursor-theme "$cursor_theme"
  gsettings set org.gnome.desktop.interface cursor-size 24
  gsettings set org.gnome.desktop.interface font-name 'Inter 11'
  gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11'
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
} || warn "gsettings failed (no D-Bus session?). Re-run later: bash bootstrap.sh 06-theme"

# Cursor fallback for X11/XWayland apps
mkdir -p "$HOME/.icons/default"
printf '[Icon Theme]\nInherits=%s\n' "$cursor_theme" > "$HOME/.icons/default/index.theme"

# --- btop (it rewrites its own config, so it isn't stowed) -----------------
btop_conf="$HOME/.config/btop/btop.conf"
mkdir -p "$(dirname "$btop_conf")"
if [[ -f "$btop_conf" ]]; then
  sed -i 's/^color_theme = .*/color_theme = "gruvbox_dark_v2"/' "$btop_conf"
else
  echo 'color_theme = "gruvbox_dark_v2"' > "$btop_conf"
fi
