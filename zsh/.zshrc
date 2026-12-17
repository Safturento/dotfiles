#  ──────────────────────────────────────────────────────────────────
#  zshrc — managed via ~/dotfiles (symlinked)
#  ──────────────────────────────────────────────────────────────────

# PATH — local bins (starship installs here, plus user scripts)
export PATH="$HOME/.local/bin:$PATH"

# Force 24-bit truecolor advertisement. Windows Terminal supports it but
# doesn't always set COLORTERM through WSL, so libraries like chalk (used
# by Claude Code) silently fall back to 256-color quantization — which
# breaks any custom theme that picks specific hex values, since each hex
# gets snapped to the nearest ANSI 256 index and re-rendered by the
# terminal's own palette.
export COLORTERM=truecolor

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS    # drop older dup when a new one comes in
setopt HIST_IGNORE_SPACE       # leading space = don't record
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY           # live-share history across panes
setopt EXTENDED_HISTORY        # timestamp entries
setopt INC_APPEND_HISTORY

# Shell behavior
setopt AUTO_CD                 # `cd` optional when path is given
setopt AUTO_PUSHD              # cd pushes onto dir stack
setopt PUSHD_IGNORE_DUPS
setopt CORRECT                 # gentle command typo correction
setopt INTERACTIVE_COMMENTS    # allow # comments at prompt
setopt NO_BEEP

# ─── Plugins ────────────────────────────────────────────────────────
# Plugins are git-cloned by install.sh into the dir below. Order matters:
#   1. zsh-completions  → adds to $fpath; must precede compinit
#   2. compinit         → loads all completion definitions
#   3. fzf-tab          → must come after compinit, before autosuggestions
#   4. zsh-autosuggestions → loads last so it can hook the line editor
ZSH_PLUGIN_DIR="$HOME/.local/share/zsh/plugins"

# zsh-completions — extra completion defs for tools that ship without them
[ -d "$ZSH_PLUGIN_DIR/zsh-completions/src" ] && \
  fpath=("$ZSH_PLUGIN_DIR/zsh-completions/src" $fpath)

# Completion
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# fzf-tab — replaces Tab menu with an fzf picker (uses FZF_DEFAULT_OPTS below)
[ -f "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh" ] && \
  source "$ZSH_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh"

# zsh-autosuggestions — ghosted history suggestion; accept with → or End
if [ -f "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
  # Dim suggestion color so it reads as a ghost against Catppuccin Mocha
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'
fi

# Key bindings — emacs (default) with a couple of niceties
bindkey -e
bindkey '^[[1;5C' forward-word    # Ctrl-Right
bindkey '^[[1;5D' backward-word   # Ctrl-Left

# ─── Tools ──────────────────────────────────────────────────────────

# starship prompt
command -v starship >/dev/null && eval "$(starship init zsh)"

# zoxide — smart cd. `z foo` jumps, `zi foo` interactive
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# fzf — Ctrl-T file picker, Alt-C cd picker. Load these first so atuin's
# init (below) can cleanly reclaim Ctrl-R for history search.
if command -v fzf >/dev/null; then
  # fzf ≥0.48 ships shell integration via `fzf --zsh` (Homebrew, recent distros)
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    # Older Ubuntu/Debian apt packages ship example scripts instead
    [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
    [ -f /usr/share/doc/fzf/examples/completion.zsh ]   && source /usr/share/doc/fzf/examples/completion.zsh
  fi
fi

# atuin — shell history with fuzzy search + optional sync. Owns Ctrl-R.
# --disable-up-arrow leaves Up doing normal previous-line navigation.
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# direnv — auto-load .envrc when entering a project dir
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# Catppuccin Mocha theme for fzf
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a \
--multi"

# Use fd for fzf if available — respects .gitignore, faster.
# Ubuntu names the binary `fdfind`; Homebrew/most others name it `fd`.
if command -v fd >/dev/null; then
  _fd_bin=fd
elif command -v fdfind >/dev/null; then
  _fd_bin=fdfind
fi
if [ -n "${_fd_bin:-}" ]; then
  export FZF_DEFAULT_COMMAND="$_fd_bin --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd_bin --type d --hidden --follow --exclude .git"
fi
unset _fd_bin

# bat — syntax-highlighted cat
export BAT_THEME="Catppuccin Mocha"

# lesspipe — make less friendly with archives, PDFs, etc.
# Homebrew installs it as lesspipe.sh; Ubuntu/Debian as /usr/bin/lesspipe.
if command -v lesspipe.sh >/dev/null; then
  export LESSOPEN="|lesspipe.sh %s"
elif [ -x /usr/bin/lesspipe ]; then
  eval "$(SHELL=/bin/sh lesspipe)"
fi

# ─── WSL / GUI ──────────────────────────────────────────────────────

# Only under WSL: set DISPLAY so Linux GUI apps find an X server. WSLg
# uses /tmp/.X11-unix/X0; older WSL2 + external X server falls back to
# the nameserver IP. Skipped entirely on macOS / native Linux.
if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
  if [ -S /tmp/.X11-unix/X0 ]; then
    export DISPLAY=:0
  else
    export DISPLAY="$(awk '/nameserver / {print $2; exit}' /etc/resolv.conf 2>/dev/null):0"
    export LIBGL_ALWAYS_INDIRECT=1
  fi
fi

# ─── Language toolchains ────────────────────────────────────────────

# fnm — Node version manager
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi

# bun — JS runtime
export BUN_INSTALL="$HOME/.bun"
[ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"

# Personal scripts directory
[ -d "$HOME/scripts" ] && export PATH="$HOME/scripts:$PATH"

# ─── Secrets ────────────────────────────────────────────────────────
# Home-level secret env file. Not tracked.
[ -f ~/.secrets.env ] && source ~/.secrets.env

# ─── Aliases ────────────────────────────────────────────────────────

# Ubuntu installs these under non-canonical names; alias to expected
command -v batcat >/dev/null && alias bat='batcat'
command -v fdfind >/dev/null && alias fd='fdfind'

# eza — modern ls. icons need a Nerd Font in the terminal
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -lh  --group-directories-first --icons=auto --git'
  alias la='eza -lah --group-directories-first --icons=auto --git'
  alias lt='eza --tree --level=2 --icons=auto'
fi

# Misc quality-of-life
alias g='git'
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias ..='cd ..'
alias ...='cd ../..'
alias mkdir='mkdir -pv'
alias py='python3'

# Reload config
alias zshreload='source ~/.zshrc'

# ─── Local overrides ────────────────────────────────────────────────
# Anything machine-specific (work tokens, employer-specific env) lives
# in ~/.zshrc.local and is NOT tracked in the dotfiles repo.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

. "$HOME/.atuin/bin/env"

export BROWSER=wslview


# Added by Antigravity CLI installer
export PATH="/home/safturento/.local/bin:$PATH"
