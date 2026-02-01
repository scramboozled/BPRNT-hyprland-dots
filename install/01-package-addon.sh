#!/usr/bin/env bash
set -Eeuo pipefail

readonly AUR_HELPER="yay"
readonly AUR_REPO="https://aur.archlinux.org/yay.git"
readonly PACMAN_CONF="/etc/pacman.conf"

abort() {
    echo "error: $1" >&2
    exit 1
}

cleanup() {
    [[ -n "${WORKDIR:-}" && -d "$WORKDIR" ]] && rm -rf "$WORKDIR"
}
trap cleanup EXIT

require_arch() {
    command -v pacman >/dev/null 2>&1 || abort "pacman not found (Arch Linux required)"
}

# ----------------------------
# Multilib enabler
# ----------------------------
enable_multilib() {
    # Escalate privileges if not root
    if [[ "$EUID" -ne 0 ]]; then
        sudo bash "$0" --enable-multilib
        return
    fi

    [[ -f "$PACMAN_CONF" ]] || abort "pacman.conf not found"

    # Already enabled
    if grep -q '^\[multilib\]' "$PACMAN_CONF"; then
        return 0
    fi

    # Ensure commented block exists
    grep -q '^\#\[multilib\]' "$PACMAN_CONF" || abort "multilib block not found in pacman.conf"

    # Uncomment multilib block (2 lines)
    sed -i -e '/^\#\[multilib\]/{s/^#//;n;s/^#//}' "$PACMAN_CONF"

    pacman -Sy
    echo "Multilib enabled."
}

# ----------------------------
# Install AUR helper (yay)
# ----------------------------
install_yay() {
    command -v "$AUR_HELPER" >/dev/null 2>&1 && return 0

    sudo pacman -S --needed --noconfirm git base-devel

    WORKDIR="$(mktemp -d)"
    git clone "$AUR_REPO" "$WORKDIR/yay"
    cd "$WORKDIR/yay"
    makepkg -si --noconfirm --needed
    echo "yay installed."
}

# ----------------------------
# Install Flatpak + Flathub
# ----------------------------
install_flatpak() {
    sudo pacman -S --needed --noconfirm flatpak

    if ! flatpak remotes | grep -q '^flathub'; then
        sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
        echo "Flathub enabled."
    else
        echo "Flathub already enabled."
    fi
}

# ----------------------------
# Main
# ----------------------------
main() {
    require_arch

    case "${1:-}" in
        --enable-multilib)
            enable_multilib
            exit 0
            ;;
    esac

    [[ "$EUID" -eq 0 ]] && abort "Please run this script as a regular user"

    enable_multilib
    install_yay
    install_flatpak

    echo "Bootstrap complete. You can now install AUR packages using yay and Flatpak apps from Flathub."
}

main "$@"
