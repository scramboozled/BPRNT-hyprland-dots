#!/bin/bash
# ╔══════════════════════════════════════════════════════════════╗
# ║  BLUEPRINT — Arch Linux Hyprland Rice Deployment Script     ║
# ║  One script. Fresh Arch install to fully riced desktop.     ║
# ╚══════════════════════════════════════════════════════════════╝

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE="$DOTFILES_DIR/deploy.log"

# ── Colors ────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

log()  { echo -e "${CYAN}[BLUEPRINT]${NC} $1"; }
ok()   { echo -e "${GREEN}[  OK  ]${NC} $1"; }
warn() { echo -e "${YELLOW}[ WARN ]${NC} $1"; }
err()  { echo -e "${RED}[ERROR ]${NC} $1"; }

# ── Pre-flight checks ────────────────────────────────────
if [[ $EUID -eq 0 ]]; then
    err "Do not run as root. The script will use sudo when needed."
    exit 1
fi

if ! command -v pacman &>/dev/null; then
    err "This script is designed for Arch Linux only."
    exit 1
fi

echo ""
echo -e "${BLUE}${BOLD}"
echo "  ╔════════════════════════════════════════╗"
echo "  ║          B L U E P R I N T             ║"
echo "  ║     Arch + Hyprland Rice Deploy        ║"
echo "  ╚════════════════════════════════════════╝"
echo -e "${NC}"
echo "  This will install packages and deploy dotfiles."
echo "  Your existing configs will be backed up."
echo ""
read -rp "  Continue? [y/N] " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || exit 0

exec > >(tee -a "$LOG_FILE") 2>&1


# ══════════════════════════════════════════════════════════
#  PHASE 1: System update & AUR helper
# ══════════════════════════════════════════════════════════

log "Updating system..."
sudo pacman -Syu --noconfirm
ok "System updated"

if ! command -v yay &>/dev/null; then
    log "Installing yay (AUR helper)..."
    sudo pacman -S --noconfirm --needed git base-devel
    TEMP_DIR=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$TEMP_DIR/yay"
    (cd "$TEMP_DIR/yay" && makepkg -si --noconfirm)
    rm -rf "$TEMP_DIR"
    ok "yay installed"
else
    ok "yay already installed"
fi


# ══════════════════════════════════════════════════════════
#  PHASE 2: Install packages
# ══════════════════════════════════════════════════════════

# ── Core Hyprland desktop ─────────────────────────────────
DESKTOP_PKGS=(
    hyprland
    hyprlock
    hypridle
    hyprshot
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    waybar
    wofi
    rofi-wayland
    dunst
    libnotify
    swww
    kitty
    dolphin
    polkit-gnome
    gnome-keyring
    libsecret
    seahorse
    qt5ct
    qt6ct
    wl-clipboard
    cliphist
    grim
    slurp
    brightnessctl
    playerctl
    pavucontrol
    papirus-icon-theme
)

# ── Audio (PipeWire) ──────────────────────────────────────
AUDIO_PKGS=(
    pipewire
    pipewire-alsa
    pipewire-pulse
    pipewire-jack
    wireplumber
)

# ── Networking & Bluetooth ────────────────────────────────
NETWORK_PKGS=(
    networkmanager
    network-manager-applet
    bluez
    bluez-utils
    blueman
)

# ── Fonts ─────────────────────────────────────────────────
FONT_PKGS=(
    ttf-jetbrains-mono-nerd
    noto-fonts
    noto-fonts-cjk
    noto-fonts-emoji
    ttf-font-awesome
    otf-font-awesome
)

# ── Shell & CLI tools ─────────────────────────────────────
SHELL_PKGS=(
    zsh
    fzf
    eza
    bat
    ripgrep
    fd
    fastfetch
    neofetch
    python-pywal
    htop
    btop
    man-db
    man-pages
    openssh
    wget
    curl
    unzip
    zip
    p7zip
    tree
)

# ── Development ───────────────────────────────────────────
DEV_PKGS=(
    git
    git-lfs
    base-devel
    cmake
    ninja
    meson
    gcc
    clang
    gdb
    python
    python-pip
    python-virtualenv
    nodejs
    npm
    jdk-openjdk
    rust
    go
    docker
    docker-compose
    docker-buildx
    postgresql
    sqlite
    neovim
    lazygit
    tmux
)

# ── Gaming ────────────────────────────────────────────────
GAMING_PKGS=(
    steam
    lutris
    wine-staging
    winetricks
    mangohud
    lib32-mangohud
    gamemode
    lib32-gamemode
    gamescope
    vulkan-icd-loader
    lib32-vulkan-icd-loader
    lib32-mesa
)

# ── Game Development ──────────────────────────────────────
GAMEDEV_PKGS=(
    godot
    blender
    gimp
)

# ── AUR packages ──────────────────────────────────────────
AUR_PKGS=(
    brave-bin
    visual-studio-code-bin
    spotify
)

install_pacman_pkgs() {
    local label="$1"
    shift
    local pkgs=("$@")
    log "Installing $label..."
    for pkg in "${pkgs[@]}"; do
        if ! pacman -Qi "$pkg" &>/dev/null; then
            sudo pacman -S --noconfirm --needed "$pkg" 2>> "$LOG_FILE" || warn "Failed to install $pkg (may be unavailable)"
        fi
    done
    ok "$label installed"
}

install_pacman_pkgs "Core desktop"           "${DESKTOP_PKGS[@]}"
install_pacman_pkgs "Audio (PipeWire)"       "${AUDIO_PKGS[@]}"
install_pacman_pkgs "Networking & Bluetooth"  "${NETWORK_PKGS[@]}"
install_pacman_pkgs "Fonts"                  "${FONT_PKGS[@]}"
install_pacman_pkgs "Shell & CLI tools"      "${SHELL_PKGS[@]}"
install_pacman_pkgs "Development tools"      "${DEV_PKGS[@]}"
install_pacman_pkgs "Gaming"                 "${GAMING_PKGS[@]}"
install_pacman_pkgs "Game development"       "${GAMEDEV_PKGS[@]}"

log "Installing AUR packages..."
for pkg in "${AUR_PKGS[@]}"; do
    if ! yay -Qi "$pkg" &>/dev/null; then
        yay -S --noconfirm --needed "$pkg" 2>> "$LOG_FILE" || warn "Failed to install AUR: $pkg"
    fi
done
ok "AUR packages installed"


# ══════════════════════════════════════════════════════════
#  PHASE 3: GPU drivers (detect & install)
# ══════════════════════════════════════════════════════════

log "Detecting GPU..."
GPU_INFO=$(lspci | grep -i 'vga\|3d\|display')

if echo "$GPU_INFO" | grep -qi nvidia; then
    log "NVIDIA GPU detected — installing drivers..."
    sudo pacman -S --noconfirm --needed \
        nvidia nvidia-utils lib32-nvidia-utils nvidia-settings \
        2>> "$LOG_FILE" || warn "NVIDIA driver install had issues"
    ok "NVIDIA drivers installed"
elif echo "$GPU_INFO" | grep -qi amd; then
    log "AMD GPU detected — installing drivers..."
    sudo pacman -S --noconfirm --needed \
        mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon \
        2>> "$LOG_FILE" || warn "AMD driver install had issues"
    ok "AMD drivers installed"
else
    log "Intel GPU detected — using default mesa drivers"
    sudo pacman -S --noconfirm --needed \
        mesa lib32-mesa vulkan-intel lib32-vulkan-intel \
        2>> "$LOG_FILE" || warn "Intel driver install had issues"
    ok "Intel drivers installed"
fi


# ══════════════════════════════════════════════════════════
#  PHASE 4: Backup existing configs
# ══════════════════════════════════════════════════════════

BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

log "Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"

backup_if_exists() {
    local src="$1"
    if [[ -e "$src" ]]; then
        local rel="${src#$HOME/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -r "$src" "$BACKUP_DIR/$rel"
    fi
}

backup_if_exists "$HOME/.config/hypr"
backup_if_exists "$HOME/.config/waybar"
backup_if_exists "$HOME/.config/kitty"
backup_if_exists "$HOME/.config/rofi"
backup_if_exists "$HOME/.config/wofi"
backup_if_exists "$HOME/.config/dunst"
backup_if_exists "$HOME/.config/gtk-3.0"
backup_if_exists "$HOME/.config/gtk-4.0"
backup_if_exists "$HOME/.config/qt5ct"
backup_if_exists "$HOME/.config/neofetch"
backup_if_exists "$HOME/.zshrc"
backup_if_exists "$HOME/.bashrc"

ok "Backup complete"


# ══════════════════════════════════════════════════════════
#  PHASE 5: Deploy dotfiles
# ══════════════════════════════════════════════════════════

log "Deploying dotfiles..."

deploy_config() {
    local src="$1"
    local dest="$2"
    mkdir -p "$(dirname "$dest")"
    cp -rf "$src" "$dest"
}

# Hyprland
deploy_config "$DOTFILES_DIR/.config/hypr"       "$HOME/.config/hypr"

# Waybar
deploy_config "$DOTFILES_DIR/.config/waybar"      "$HOME/.config/waybar"

# Kitty
deploy_config "$DOTFILES_DIR/.config/kitty"       "$HOME/.config/kitty"

# Rofi
deploy_config "$DOTFILES_DIR/.config/rofi"        "$HOME/.config/rofi"

# Wofi
deploy_config "$DOTFILES_DIR/.config/wofi"        "$HOME/.config/wofi"

# Dunst
deploy_config "$DOTFILES_DIR/.config/dunst"       "$HOME/.config/dunst"

# Neofetch
deploy_config "$DOTFILES_DIR/.config/neofetch"    "$HOME/.config/neofetch"

# GTK
deploy_config "$DOTFILES_DIR/.config/gtk-3.0"     "$HOME/.config/gtk-3.0"
deploy_config "$DOTFILES_DIR/.config/gtk-4.0"     "$HOME/.config/gtk-4.0"

# Qt
deploy_config "$DOTFILES_DIR/.config/qt5ct"       "$HOME/.config/qt5ct"

# Electron Wayland flags
cp "$DOTFILES_DIR/.config/electron-flags.conf" "$HOME/.config/electron-flags.conf"
cp "$DOTFILES_DIR/.config/electron-flags.conf" "$HOME/.config/electron25-flags.conf"
cp "$DOTFILES_DIR/.config/electron-flags.conf" "$HOME/.config/code-flags.conf"

# Shell configs
cp "$DOTFILES_DIR/.zshrc"  "$HOME/.zshrc"
cp "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"

# Wallpapers
mkdir -p "$HOME/wallpapers"
if [[ -d "$DOTFILES_DIR/wallpapers" ]] && ls "$DOTFILES_DIR/wallpapers/"*.{png,jpg,jpeg} &>/dev/null 2>&1; then
    cp "$DOTFILES_DIR/wallpapers/"* "$HOME/wallpapers/"
    ok "Wallpapers copied"
else
    warn "No wallpapers found in $DOTFILES_DIR/wallpapers/"
    warn "Place your wallpaper at ~/wallpapers/wallpaper.png"
fi

# Make scripts executable
chmod +x "$HOME/.config/hypr/autostart.sh"
chmod +x "$HOME/.config/hypr/autostart.conf"
chmod +x "$HOME/.config/waybar/date.sh"

ok "Dotfiles deployed"


# ══════════════════════════════════════════════════════════
#  PHASE 6: Shell setup (Zsh + Oh My Zsh + plugins)
# ══════════════════════════════════════════════════════════

log "Setting up Zsh..."

# Install Oh My Zsh (unattended)
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    log "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh My Zsh installed"
else
    ok "Oh My Zsh already installed"
fi

# Install Powerlevel10k theme
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [[ ! -d "$P10K_DIR" ]]; then
    log "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
    ok "Powerlevel10k installed"
else
    ok "Powerlevel10k already installed"
fi

# Install zsh-autosuggestions
ZSH_AS_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
if [[ ! -d "$ZSH_AS_DIR" ]]; then
    log "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_AS_DIR"
    ok "zsh-autosuggestions installed"
else
    ok "zsh-autosuggestions already installed"
fi

# Install zsh-syntax-highlighting
ZSH_SH_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
if [[ ! -d "$ZSH_SH_DIR" ]]; then
    log "Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_SH_DIR"
    ok "zsh-syntax-highlighting installed"
else
    ok "zsh-syntax-highlighting already installed"
fi

# Set Zsh as default shell
if [[ "$SHELL" != *"zsh"* ]]; then
    log "Setting Zsh as default shell..."
    chsh -s "$(which zsh)"
    ok "Default shell set to Zsh"
else
    ok "Zsh is already the default shell"
fi

# Re-deploy .zshrc (oh-my-zsh install overwrites it)
cp "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
ok "Shell setup complete"


# ══════════════════════════════════════════════════════════
#  PHASE 7: Enable system services
# ══════════════════════════════════════════════════════════

log "Enabling system services..."

sudo systemctl enable --now NetworkManager 2>/dev/null || true
sudo systemctl enable --now bluetooth 2>/dev/null || true
sudo systemctl enable --now docker 2>/dev/null || true
sudo systemctl enable --now sshd 2>/dev/null || true

# Add user to necessary groups
sudo usermod -aG docker "$USER" 2>/dev/null || true
sudo usermod -aG gamemode "$USER" 2>/dev/null || true

ok "Services enabled"


# ══════════════════════════════════════════════════════════
#  PHASE 8: Font configuration
# ══════════════════════════════════════════════════════════

log "Configuring fonts..."

# Xresources for XWayland DPI
cat > "$HOME/.Xresources" << 'EOF'
Xft.dpi: 120
Xft.antialias: true
Xft.hinting: true
Xft.hintstyle: hintslight
Xft.rgba: rgb
EOF

# Refresh font cache
fc-cache -fv &>/dev/null

ok "Fonts configured"


# ══════════════════════════════════════════════════════════
#  DONE
# ══════════════════════════════════════════════════════════

echo ""
echo -e "${GREEN}${BOLD}"
echo "  ╔════════════════════════════════════════╗"
echo "  ║       BLUEPRINT deploy complete!       ║"
echo "  ╚════════════════════════════════════════╝"
echo -e "${NC}"
echo "  Backup saved to: $BACKUP_DIR"
echo "  Deploy log: $LOG_FILE"
echo ""
echo -e "  ${YELLOW}Next steps:${NC}"
echo "  1. Place your wallpaper at ~/wallpapers/wallpaper.png"
echo "  2. Run 'p10k configure' to set up your terminal prompt"
echo "  3. Log out and select Hyprland from your display manager"
echo "  4. For NVIDIA Optimus laptops, install 'envycontrol' from AUR"
echo ""
echo -e "  ${CYAN}Keybinds cheat sheet:${NC}"
echo "  SUPER + Q          Terminal (Kitty)"
echo "  SUPER + R          App launcher (Wofi)"
echo "  SUPER + B          Browser (Brave)"
echo "  SUPER + E          File manager (Dolphin)"
echo "  SUPER + F          Fullscreen"
echo "  SUPER + L          Lock screen"
echo "  SUPER + Z          Screenshot (fullscreen)"
echo "  SUPER + SHIFT + Z  Screenshot (region)"
echo "  SUPER + SHIFT + V  Clipboard history"
echo "  SUPER + C          Close window"
echo "  SUPER + V          Toggle floating"
echo "  SUPER + 1-0        Switch workspace"
echo ""
