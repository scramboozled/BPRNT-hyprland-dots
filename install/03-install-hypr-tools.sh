#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Hyprland aesthetic & UX tools"

# --------------------------------------------------
# Sanity checks
# --------------------------------------------------
if ! command -v pacman &>/dev/null; then
  echo "❌ pacman not found. This script is for Arch-based systems only."
  exit 1
fi

if ! command -v yay &>/dev/null; then
  echo "❌ yay not found. Run 02-yay.sh first."
  exit 1
fi

# --------------------------------------------------
# Pacman packages (official repos ONLY)
# --------------------------------------------------
PACMAN_PKGS=(
  # Bars / launchers / notifications
  waybar
  wofi
  swaync

  # Wallpaper / lock / idle
  hyprpaper
  hyprlock
  hypridle

  # Screenshots / clipboard
  grim
  slurp
  wl-clipboard

  # Audio / brightness / media
  pipewire
  wireplumber
  pavucontrol
  playerctl
  brightnessctl

  # Fonts / icons / cursors
  ttf-jetbrains-mono-nerd
  papirus-icon-theme
)

echo "==> Installing pacman packages"
sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"

# --------------------------------------------------
# AUR packages (keep minimal)
# --------------------------------------------------
AUR_PKGS=(
  swww
)

if [[ ${#AUR_PKGS[@]} -gt 0 ]]; then
  echo "==> Installing AUR packages"
  yay -S --needed --noconfirm "${AUR_PKGS[@]}"
fi

# --------------------------------------------------
# Done
# --------------------------------------------------
echo "✅ Hyprland aesthetic tools installed successfully"
echo "ℹ️  Next steps:"
echo "   - Copy/symlink configs to ~/.config"
echo "   - Set cursor & icon theme"
