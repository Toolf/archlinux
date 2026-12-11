# Linux Workstation: Arch + Hyprland + Gruvbox

A reproducible development workstation: **Arch Linux**, the **Hyprland** tiling compositor,
**Gruvbox Dark** everywhere, and tooling for **Python, Rust and Clojure**. Tuned for an AMD Radeon GPU.

| Layer | Choice |
|---|---|
| Compositor | Hyprland (blur, rounded corners, animations), launched through uwsm |
| Bar / launcher / notifications | Waybar · Rofi · Mako |
| Lock / idle / power menu | hyprlock · hypridle · wlogout |
| Login | greetd + tuigreet |
| Terminal / shell | Kitty · zsh + Starship · tmux |
| CLI | eza, bat, fd, ripgrep, fzf, zoxide, lazygit, delta, yazi, btop |
| Editors | Neovim (LazyVim) · VS Code |
| Python | uv (Python versions, venvs, tools) · ruff · basedpyright |
| Rust | rustup · rust-analyzer · clippy · bacon · lldb |
| Clojure | OpenJDK · Clojure CLI · Leiningen · babashka · clojure-lsp · clj-kondo · Calva / Conjure |
| Containers | Docker + Compose · lazydocker |
| File sharing | Samba: `~/public` shared on the LAN |
| Safety net | Btrfs + snapper (snapshot before and after every pacman transaction) |

---

## 1. Install Arch

1. Download the ISO from <https://archlinux.org/download/> and write it to a USB stick (Rufus or Ventoy on Windows).
2. **Back up anything you need from Windows.** This setup uses the whole disk.
3. Boot the USB. On Wi-Fi, connect first: `iwctl` → `station wlan0 connect <SSID>`.
4. Run `archinstall` and choose:

| Setting | Value |
|---|---|
| Disk configuration | Use the best-effort default partition layout → whole disk |
| Filesystem | **btrfs**, default subvolumes, **compression: zstd** |
| Bootloader | systemd-boot (or GRUB) |
| Profile | **Minimal** (the scripts install the desktop) |
| Audio | **pipewire** |
| Network | **NetworkManager** |
| Kernels | `linux` (optionally also `linux-lts` as a fallback) |
| Additional packages | `git` |
| User | create one with **sudo** rights |

5. Reboot and remove the USB stick.

## 2. Run the bootstrap

Log in on the console, then:

```bash
nmtui                                   # connect to Wi-Fi if needed
git clone <your-repo-url> ~/linux_workstation
cd ~/linux_workstation
bash bootstrap.sh
sudo reboot
```

This takes about 15–30 minutes. Every step can be run again safely. To run selected steps only:

```bash
bash bootstrap.sh 05-dotfiles 06-theme
```

| Step | Does |
|---|---|
| `00-preflight` | Checks for Arch, a non-root user and internet access |
| `01-base` | pacman tweaks, paru (AUR), microcode, Mesa/Vulkan, PipeWire, Bluetooth, snapper |
| `02-desktop` | Hyprland stack, apps, fonts, Gruvbox GTK, icon and cursor themes |
| `03-shell` | zsh, Starship, CLI tools, Neovim |
| `04-dev` | Python/uv, Rust/rustup, Clojure, Docker, VS Code and its extensions |
| `05-dotfiles` | Symlinks `dotfiles/*` into `~` with GNU stow (existing files go to `~/.dotfiles-backup/`) |
| `06-theme` | Wallpaper, GTK theme, gsettings, cursor, btop theme |
| `07-services` | NetworkManager, Bluetooth, Docker, greetd login screen |
| `08-samba` | Shares `~/public` over Samba on the LAN (asks for a Samba password once) |

## 3. First login checklist

- [ ] `hyprctl monitors`, then set your resolution and refresh rate in `~/.config/hypr/hyprland.conf`
- [ ] `vainfo` and `vulkaninfo --summary` show the Radeon GPU
- [ ] Open `nvim` once and wait while LazyVim installs its plugins and language servers
- [ ] `ssh-keygen -t ed25519`, then `gh auth login`
- [ ] The wallpaper is `wallpapers/moonlit-maple-shrine.png`. To change it, drop an image into
      `wallpapers/`, set `WALLPAPER=` in `scripts/06-theme.sh`, then run `bash bootstrap.sh 06-theme`
      and log out and back in (`Super + Shift + M`).
      More Gruvbox wallpapers: <https://github.com/AngelJumbo/gruvbox-wallpapers>
- [ ] `sudo snapper -c root list` shows snapshots
- [ ] From another machine, open `\\<hostname>\public` (Windows) or `smb://<hostname>/public`
      and log in as your user with the Samba password. Only `192.168.0.*` may connect: change
      `hosts allow` in `system/samba/smb.conf` for another subnet, then `bash bootstrap.sh 08-samba`.

## Keybindings

`Super` = Windows key.

| Keys | Action |
|---|---|
| `Super + Enter` | Terminal (kitty) |
| `Super + Space` | App launcher |
| `Super + E / B / C` | Files / Firefox / VS Code |
| `Super + Q` | Close window |
| `Super + H J K L` (or arrows) | Move focus |
| `Super + Shift + H J K L` | Move window |
| `Super + Ctrl + H J K L` | Resize window |
| `Super + 1…0` | Switch workspace |
| `Super + Shift + 1…0` | Send window to workspace |
| `Super + T` | Toggle floating |
| `Super + F` / `Super + M` | Fullscreen / maximize |
| `Super + S` | Toggle split direction |
| `` Super + ` `` | Scratchpad |
| `Super + V` | Clipboard history |
| `Super + Shift + S` | Screenshot a region (opens editor) |
| `Print` | Screenshot the full screen to the clipboard |
| `Super + Shift + C` | Color picker |
| `Super + Escape` | Lock |
| `Super + Shift + Escape` | Power menu |
| `Super + Shift + R` | Reload Hyprland and Waybar |
| `Super + Shift + M` | Log out |

tmux uses `Ctrl+a` as its prefix: `|` and `-` split panes, `h j k l` move between them.

## Language quick start

```bash
# Python
uv init myapp && cd myapp && uv add requests && uv run main.py

# Rust
cargo new myapp && cd myapp && bacon        # bacon re-checks on every save

# Clojure
clj                                          # plain REPL
bb -e '(+ 1 2)'                              # babashka for scripts
lein new app myapp                           # Leiningen project
# A deps.edn project: create deps.edn + src/, then start a REPL from the editor:
#   VS Code: Calva "Start a Project REPL and Connect (Jack-In)"
#   Neovim:  Conjure connects to an nREPL, <localleader>e evaluates the form under the cursor
```

## Repo layout

```
bootstrap.sh             runs scripts/ in order
scripts/                 one script per step, shared helpers in lib.sh
packages/*.txt           package lists (repo and AUR mixed, installed with paru)
dotfiles/<app>/...       mirrors $HOME, linked with GNU stow
system/                  configs for /etc, installed by their step script
wallpapers/              images copied to ~/.local/share/wallpapers
```

To change a config, edit the file in `dotfiles/`. It is symlinked into `~`, so the change applies immediately.
Commit it to keep it.

## Recovery

If an update breaks the system, list the snapshots with `sudo snapper -c root list` and roll back with
`sudo snapper -c root undochange <pre>..<post>`. To boot straight into a snapshot from the boot menu,
add `grub-btrfs` (GRUB) or `limine-snapper-sync` (Limine).
