# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ── Oh My Zsh ─────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
POWERLEVEL9K_MODE="nerdfont-complete"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  docker
  sudo
  extract
)

source $ZSH/oh-my-zsh.sh

# ── Pywal colors (run once per session, not subshells) ────
if [[ -z "$WAL_LOADED" && -f ~/wallpapers/wallpaper.png ]]; then
  wal -i ~/wallpapers/wallpaper.png -q
  export WAL_LOADED=1
fi

# ── Environment ───────────────────────────────────────────
export EDITOR='nvim'
export VISUAL='nvim'
export LANG=en_US.UTF-8
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# ── Aliases ───────────────────────────────────────────────
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first'
alias lt='eza --tree --icons --level=2'
alias cat='bat --style=plain'
alias grep='rg'
alias vim='nvim'
alias gs='git status'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias dc='docker compose'
alias fetch='fastfetch'
alias cls='clear'

# ── Powerlevel10k ─────────────────────────────────────────
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
