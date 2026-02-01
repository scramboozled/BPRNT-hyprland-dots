#!/usr/bin/env bash
set -euo pipefail

echo "--------------------------------------------------"
echo "  GPU + Kernel Auto-Fix & Driver Setup (Arch)"
echo "--------------------------------------------------"

# ---- Root check ----
if [[ $EUID -ne 0 ]]; then
  echo "ERROR: Run as root (sudo)."
  exit 1
fi

# ---- Detect kernel ----
KERNEL="$(uname -r)"
echo "Running kernel: $KERNEL"

if pacman -Qq linux &>/dev/null && [[ -d /usr/lib/modules/$KERNEL/build ]]; then
  KERNEL_BASE="linux"
elif pacman -Qq linux-lts &>/dev/null && [[ -d /usr/lib/modules/$KERNEL/build ]]; then
  KERNEL_BASE="linux-lts"
else
  KERNEL_BASE="custom"
fi

echo "Kernel type: $KERNEL_BASE"
echo "--------------------------------------------------"

# ---- Detect GPU(s) ----
GPU_INFO="$(lspci | grep -E 'VGA|3D')"
echo "Detected GPU(s):"
echo "$GPU_INFO"
echo "--------------------------------------------------"

HAS_NVIDIA=false
HAS_AMD=false
HAS_INTEL=false

grep -qi nvidia <<<"$GPU_INFO" && HAS_NVIDIA=true
grep -qi amd <<<"$GPU_INFO" && HAS_AMD=true
grep -qi intel <<<"$GPU_INFO" && HAS_INTEL=true

# ---- NVIDIA + unsupported kernel auto-fix ----
if $HAS_NVIDIA && [[ "$KERNEL_BASE" == "custom" ]]; then
  echo "NVIDIA detected with unsupported kernel."
  echo "Installing Arch supported kernel (linux + headers)..."
  echo "--------------------------------------------------"

  pacman -S --needed linux linux-headers

  echo "--------------------------------------------------"
  echo "Kernel installed successfully."
  echo "REBOOT REQUIRED."
  echo "After reboot, re-run this script."
  echo "--------------------------------------------------"
  exit 0
fi

# ---- Package lists ----
PKGS_COMMON="mesa lib32-mesa vulkan-icd-loader lib32-vulkan-icd-loader vulkan-tools"
PKGS_INTEL="vulkan-intel lib32-vulkan-intel"
PKGS_AMD="vulkan-radeon lib32-vulkan-radeon"
PKGS_NVIDIA="nvidia nvidia-utils lib32-nvidia-utils"

# ---- Intel ----
if $HAS_INTEL; then
  echo "Installing Intel GPU stack..."
  pacman -S --needed $PKGS_COMMON $PKGS_INTEL
  echo "--------------------------------------------------"
fi

# ---- AMD ----
if $HAS_AMD; then
  echo "Installing AMD GPU stack..."
  pacman -S --needed $PKGS_COMMON $PKGS_AMD
  echo "--------------------------------------------------"
fi

# ---- NVIDIA ----
if $HAS_NVIDIA; then
  echo "Installing NVIDIA GPU stack..."
  pacman -S --needed linux-headers $PKGS_NVIDIA
  echo "--------------------------------------------------"
fi

# ---- Initramfs ----
echo "Rebuilding initramfs..."
mkinitcpio -P

echo "--------------------------------------------------"
echo "Setup completed successfully."
echo "If NVIDIA was installed, reboot is recommended."
echo "--------------------------------------------------"
