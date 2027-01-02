# dotfiles

My personal Arch Linux desktop configuration, plus a bootstrap script to
rebuild the same setup after a fresh install or distro hop.

## Contents

```
.config/
├── sway/     # Sway window manager
├── hypr/     # Hyprland window manager
├── kitty/    # Kitty terminal
├── mako/     # Mako notification daemon
├── nvim/     # Neovim
├── rofi/     # Rofi launcher
└── waybar/   # Waybar status bar
install.sh    # Bootstrap script
packages/
├── arch.txt     # Common official repo packages
├── sway.txt     # Sway-only official repo packages
├── hyprland.txt # Hyprland-only official repo packages
└── aur.txt      # AUR packages
.zshrc        # Zsh configuration (Oh My Zsh + Powerlevel10k)
.zprofile     # Login-shell startup (fastfetch on tty only)
.p10k.zsh     # Powerlevel10k prompt configuration
```

## Fresh install (Arch Linux)

```sh
git clone https://github.com/Syntricy/dotfiles.git
cd dotfiles
./install.sh
```

The script will:

1. Ask whether to set up Sway, Hyprland or both (or take `--wm`), then install
   the packages in `packages/arch.txt`, the chosen WM list
   (`packages/sway.txt` / `packages/hyprland.txt`) and `packages/aur.txt`
   (building `yay` first if no AUR helper is present).
2. Install Oh My Zsh and the Powerlevel10k theme.
3. Back up any existing configs to `~/.config-backup-<timestamp>/`.
4. Symlink this repo's configs into `~/.config/` and `.zshrc` / `.zprofile` /
   `.p10k.zsh` into `$HOME`.
5. Set zsh as your default shell.

Useful flags:

```sh
./install.sh --wm sway        # set up only Sway (or: --wm hyprland / both)
./install.sh --configs-only   # only back up and symlink, no packages/shell
./install.sh --no-packages    # skip package installation
./install.sh --no-shell       # skip Oh My Zsh / p10k / chsh
./install.sh --yes            # non-interactive
```

Afterwards, log out and back in, then start your session:

```sh
uwsm start sway.desktop
uwsm start hyprland.desktop
```

## Manual install (other distros)

Clone the repository and copy (or symlink) the files into your home directory:

```sh
git clone https://github.com/Syntricy/dotfiles.git
cd dotfiles

# Copy the configs
cp -r .config/* ~/.config/
cp .zshrc .zprofile .p10k.zsh ~/
```

Or symlink them instead of copying:

```sh
ln -sf "$PWD/.zshrc" ~/.zshrc
ln -sf "$PWD/.zprofile" ~/.zprofile
ln -sf "$PWD/.p10k.zsh" ~/.p10k.zsh
for dir in .config/*; do
  ln -sfn "$PWD/$dir" "$HOME/.config/$(basename "$dir")"
done
```

## Backing up changes

After editing your live configs, run:

```sh
backup
```

This copies the tracked configs into the repo, commits, and pushes to GitHub.
`backup` is defined in `.zshrc`; it uses `$DOTFILES` (default `~/dotfiles`) as
the repo location.

## Applying changes on another machine

After pushing with `backup`, run this on the other machine:

```sh
dotpull
```

`dotpull` pulls the repo and copies its configs into `~/.config` and `$HOME`
(the inverse of `backup`). Live files that differ are backed up to
`~/.config-backup-<timestamp>/` first, and Sway/Hyprland/Waybar/Mako/Kitty are
reloaded automatically when they are running. Start a new shell (`exec zsh`)
to pick up `.zshrc` changes.

## Notes

- Machine-specific values may need editing after install:
  - `~/.config/hypr/monitors.lua` — monitor names and positions
  - `~/.config/waybar/config` — network interface names (`enp3s0f0`, `wlan0`)
- GPU drivers, a display manager, and the Skyrim cursor theme are not handled
  by `install.sh`.
- Backups (`*.bak.*`) are included for reference and can be ignored.
