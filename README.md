# dotfiles

My personal Linux desktop configuration files.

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
.zshrc        # Zsh shell configuration
```

## Installation

Clone the repository and copy (or symlink) the files into your home directory:

```sh
git clone https://github.com/Syntricy/dotfiles.git
cd dotfiles

# Copy the configs
cp -r .config/* ~/.config/
cp .zshrc ~/.zshrc
```

Or symlink them instead of copying:

```sh
ln -sf "$PWD/.zshrc" ~/.zshrc
for dir in .config/*; do
  ln -sfn "$PWD/$dir" "$HOME/.config/$(basename "$dir")"
done
```

## Notes

- Backups (`*.bak.*`) are included for reference and can be ignored.
- Some configs reference local paths or installed packages; adjust as needed for your machine.
