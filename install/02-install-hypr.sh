#!/usr/bin/env bash
set -Eeuo pipefail

abort() {
  printf "error: %s\n" "$1" >&2
  exit 1
}

require_arch() {
  command -v pacman >/dev/null 2>&1 || abort "pacman not found (Arch Linux required)"
}

require_multilib() {
  pacman -Sl multilib >/dev/null 2>&1 || abort "multilib not enabled"
}

main() {
  require_arch
  require_multilib

  sudo pacman -S --needed --noconfirm \
    hyprland \
    wayland \
    wayland-protocols \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal \
    wlroots \
    mesa \
    libdrm \
    pipewire \
    pipewire-audio \
    pipewire-alsa \
    pipewire-pulse \
    wireplumber \
    polkit \
    dbus \
    seatd \
    grim \
    slurp \
    foot \
    wofi
}

main "$@"
