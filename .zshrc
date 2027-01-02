if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

 ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
 if [[ -n $SSH_CONNECTION ]]; then
   export EDITOR='vim'
 else
   export EDITOR='nvim'
 fi


alias akeru="uwsm start -g -1 sway.desktop"
alias akeruu="uwsm start -g -1 hyprland.desktop"
alias tojiru=poweroff
alias key="vim .config/hypr/keybindings.conf"
alias mina="wine /home/syntricy/Games/Mina/MinaTheHollower.exe"
alias isaac="wine /home/syntricy/Games/TBOI/isaac.exe"
alias sleep="systemctl suspend"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

export PATH="$HOME/.local/bin:$HOME/.config/emacs/bin:$PATH"

# opencode
export PATH=/home/syntricy/.opencode/bin:$PATH

# ── dotfiles backup ──────────────────────────────────────────────────────────
# Type `backup` to copy your live configs into the repo and push to GitHub.
export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

backup() {
  local repo="$DOTFILES"
  local -a dirs=(sway hypr kitty mako nvim rofi waybar)
  local -a files=(.zshrc .zprofile .p10k.zsh)
  local d f

  if [[ ! -d "$repo/.git" ]]; then
    print -u2 "backup: no dotfiles repo at $repo"
    print -u2 "backup: clone it with: git clone https://github.com/Syntricy/dotfiles.git $repo"
    return 1
  fi

  for d in "${dirs[@]}"; do
    [[ -d "$HOME/.config/$d" ]] || continue
    # Already symlinked into the repo? Nothing to copy.
    [[ "$(readlink -f "$HOME/.config/$d")" == "$(readlink -f "$repo/.config/$d")" ]] && continue
    mkdir -p "$repo/.config/$d"
    cp -a "$HOME/.config/$d/." "$repo/.config/$d/"
  done

  for f in "${files[@]}"; do
    [[ -f "$HOME/$f" ]] || continue
    [[ "$(readlink -f "$HOME/$f")" == "$(readlink -f "$repo/$f")" ]] && continue
    cp -L "$HOME/$f" "$repo/$f"
  done

  git -C "$repo" add -A
  if git -C "$repo" diff --cached --quiet; then
    print "backup: already up to date"
    return 0
  fi

  git -C "$repo" commit -m "backup: $(date '+%Y-%m-%d %H:%M:%S')" || return 1
  if git -C "$repo" push; then
    print "backup: pushed to $(git -C "$repo" remote get-url origin)"
  else
    print -u2 "backup: committed locally, but push failed"
    return 1
  fi
}

# ── shortcuts ────────────────────────────────────────────────────────────────
# `update` = copy live configs into the repo, commit, and push (same as backup).
alias update='backup'

# `dotpull` = pull the latest dotfiles from GitHub and apply them to this
# machine: backs up any live copies that differ, copies the repo's configs
# into ~/.config and ~, then reloads running apps where possible.
# (Inverse of `backup`: backup goes live -> repo, dotpull goes repo -> live.)
dotpull() {
  local repo="$DOTFILES"
  local stamp backup
  local -a dirs=(sway hypr kitty mako nvim rofi waybar)
  local -a files=(.zshrc .zprofile .p10k.zsh)
  local d f src dest changed=0

  if [[ ! -d "$repo/.git" ]]; then
    print -u2 "dotpull: no dotfiles repo at $repo"
    print -u2 "dotpull: clone it with: git clone https://github.com/Syntricy/dotfiles.git $repo"
    return 1
  fi

  # 1. Latest from GitHub. Offline is not fatal: apply the local repo state.
  if ! git -C "$repo" pull --ff-only; then
    print -u2 "dotpull: pull failed (offline or diverged) - applying the local repo anyway"
  fi

  stamp="$(date +%Y%m%d-%H%M%S)"
  backup="$HOME/.config-backup-$stamp"

  # 2. Copy repo -> $HOME. Anything that differs is backed up first.
  for d in "${dirs[@]}"; do
    src="$repo/.config/$d"
    dest="$HOME/.config/$d"
    [[ -d "$src" ]] || continue

    # Already a symlink into the repo? It is live already.
    [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]] && continue

    if [[ -e "$dest" || -L "$dest" ]] && ! diff -rq "$src" "$dest" >/dev/null 2>&1; then
      mkdir -p "$backup/.config"
      cp -a "$dest" "$backup/.config/" || { print -u2 "dotpull: could not back up $dest"; return 1 }
      changed=1
      print "dotpull: backed up ~/.config/$d"
    fi

    mkdir -p "$dest"
    cp -a "$src/." "$dest/"
    print "dotpull: applied ~/.config/$d"
  done

  for f in "${files[@]}"; do
    src="$repo/$f"
    dest="$HOME/$f"
    [[ -f "$src" ]] || continue

    [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]] && continue

    if [[ -e "$dest" || -L "$dest" ]] && ! cmp -s "$src" "$dest"; then
      mkdir -p "$backup"
      cp -a "$dest" "$backup/$f" || { print -u2 "dotpull: could not back up $dest"; return 1 }
      changed=1
      print "dotpull: backed up ~/$f"
    fi

    cp -f "$src" "$dest"
    print "dotpull: applied ~/$f"
  done

  # 3. Reload what is running so the new config is used right away.
  pgrep -x sway     >/dev/null 2>&1 && swaymsg reload        >/dev/null 2>&1
  pgrep -x Hyprland >/dev/null 2>&1 && hyprctl reload        >/dev/null 2>&1
  pgrep -x waybar   >/dev/null 2>&1 && pkill -SIGUSR2 -x waybar >/dev/null 2>&1
  pgrep -x mako     >/dev/null 2>&1 && makoctl reload        >/dev/null 2>&1
  pgrep -x kitty    >/dev/null 2>&1 && pkill -SIGUSR1 -x kitty  >/dev/null 2>&1

  print ""
  print "dotpull: done (repo at $(git -C "$repo" rev-parse --short HEAD))"
  (( changed )) && print "dotpull: previous files saved in $backup"
  print "dotpull: reload your shell with:  exec zsh"
  print "dotpull: restart apps that did not reload themselves (e.g. nvim)"
}
