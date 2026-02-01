#!/usr/bin/env bash
set -euo pipefail

log()  { printf "\n\033[1;34m==>\033[0m %s\n" "$*"; }
warn() { printf "\033[1;33m[WARN]\033[0m %s\n" "$*"; }
die()  { printf "\033[1;31m[ERR]\033[0m %s\n" "$*"; exit 1; }

# Never run entire script as root (AUR makepkg must be user)
if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  die "Do NOT run as root. Run as your normal user."
fi

need_cmd() { command -v "$1" >/dev/null 2>&1 || die "Missing command: $1"; }

detect_aur_helper() {
  if command -v yay >/dev/null 2>&1; then
    echo "yay"
  elif command -v paru >/dev/null 2>&1; then
    echo "paru"
  else
    echo ""
  fi
}

install_pacman() {
  log "pacman: $*"
  sudo pacman -S --needed --noconfirm "$@"
}

ensure_tls_basics() {
  # Time + certs reduce TLS flakiness
  sudo timedatectl set-ntp true >/dev/null 2>&1 || true
  sudo pacman -Syu --noconfirm ca-certificates ca-certificates-utils openssl git curl >/dev/null 2>&1 || true
  sudo update-ca-trust >/dev/null 2>&1 || true

  # Some networks/middleboxes behave better with HTTP/1.1 than HTTP/2
  git config --global http.version HTTP/1.1 || true
}

ensure_flatpak() {
  if ! command -v flatpak >/dev/null 2>&1; then
    install_pacman flatpak
  fi
  if ! flatpak remotes --columns=name 2>/dev/null | grep -qx flathub; then
    log "Adding Flathub"
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  fi
}

install_flatpak_app() {
  local appid="$1"
  ensure_flatpak
  if flatpak info "$appid" >/dev/null 2>&1; then
    log "Flatpak already installed: $appid"
  else
    log "Flatpak install: $appid"
    flatpak install -y flathub "$appid"
  fi
}

is_tls_error_log() {
  # Detect the class of errors you hit: unexpected EOF / broken pipe / TLS connect error
  grep -qiE 'TLS connect error|unexpected eof|Broken pipe|SSL routines' "$1"
}

install_aur_one() {
  local pkg="$1"
  local helper
  helper="$(detect_aur_helper)"
  [[ -z "$helper" ]] && { warn "No yay/paru. Skipping AUR pkg: $pkg"; return 1; }

  local tries=3
  local i=1
  local out

  while (( i <= tries )); do
    out="$(mktemp)"
    log "AUR ($helper) attempt $i/$tries: $pkg"

    # IMPORTANT: no sudo here
    if "$helper" -S --needed --noconfirm "$pkg" >"$out" 2>&1; then
      rm -f "$out"
      return 0
    fi

    if is_tls_error_log "$out"; then
      warn "AUR TLS/network failure while fetching/building: $pkg"
      warn "Applying TLS mitigation and retrying..."
      ensure_tls_basics
      rm -f "$out"
      sleep 2
      ((i++))
      continue
    fi

    # Non-TLS error: show log tail, stop retrying
    warn "AUR install failed for $pkg (non-TLS). Last lines:"
    tail -n 20 "$out" || true
    rm -f "$out"
    return 1
  done

  # Final failure after retries (TLS class)
  warn "AUR install still failing for $pkg after $tries attempts."
  return 2
}

install_aur_with_fallback() {
  local pkg="$1"

  if install_aur_one "$pkg"; then
    return 0
  fi

  # If AUR fails repeatedly, fallback map:
  # - Brave -> Flatpak
  # - Postman -> Flatpak (you already chose Flatpak)
  # - GitKraken -> Flatpak (you already chose Flatpak)
  # - docker-desktop -> no good fallback (warn)
  case "$pkg" in
    brave-bin)
      warn "Falling back to Flatpak Brave (com.brave.Browser)"
      install_flatpak_app "com.brave.Browser"
      ;;
    docker-desktop)
      warn "docker-desktop has no reliable Flatpak replacement."
      warn "If this keeps failing: skip it and use Docker Engine + Compose (already installed)."
      return 1
      ;;
    grimblast-git)
      warn "Skipping grimblast-git (you chose hyprshot)."
      return 0
      ;;
    *)
      warn "No fallback configured for: $pkg"
      return 1
      ;;
  esac
}

# -------------------------
# Your package plan (final)
# -------------------------

need_cmd pacman

log "Sync pacman DB"
sudo pacman -Sy --noconfirm

PACMAN_PKGS=(
  rofi kitty firefox nautilus dolphin code neovim
  gvfs gvfs-mtp gvfs-smb
  git ripgrep fd fzf

  docker docker-compose

  steam mangohud gamemode

  pavucontrol blueman nm-connection-editor system-config-printer
  btop mission-center
  wl-clipboard cliphist
  swappy

  papirus-icon-theme
  ttf-jetbrains-mono-nerd
  ttc-iosevka
  fastfetch
  zsh
)

install_pacman "${PACMAN_PKGS[@]}"

log "Enable Docker service"
sudo systemctl enable --now docker

if getent group docker >/dev/null 2>&1; then
  if id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
    log "User '$USER' already in docker group"
  else
    log "Adding '$USER' to docker group (log out/in required)"
    sudo usermod -aG docker "$USER"
  fi
fi

# Flatpak apps you chose
install_flatpak_app "com.discordapp.Discord"
install_flatpak_app "md.obsidian.Obsidian"
install_flatpak_app "com.spotify.Client"
install_flatpak_app "com.getpostman.Postman"
install_flatpak_app "com.axosoft.GitKraken"

# AUR apps (installed one-by-one with retries and fallbacks)
# NOTE: grimblast-git intentionally omitted (hyprshot replaces it)
AUR_PKGS=(
  brave-bin
  docker-desktop
  dbeaver
  hyprshot
)

# Apply TLS mitigation once up front too (cheap, helps a lot)
ensure_tls_basics

for p in "${AUR_PKGS[@]}"; do
  install_aur_with_fallback "$p" || true
done

log "Done."
echo "If docker group changed: log out/in (or reboot) to use docker without sudo."
