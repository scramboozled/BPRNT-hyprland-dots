#!/bin/bash

cd ~

install_yay() {
    if ! command -v yay &> /dev/null; then
        echo "=== yay not found. Installing yay... ==="
        sudo pacman -S --noconfirm --needed git base-devel
        cd /tmp || exit
        git clone https://aur.archlinux.org/yay.git
        cd yay || exit
        makepkg -si --noconfirm
        cd ~ || exit
    else
        echo "=== yay is already installed. ==="
    fi
}

official_packages=(
base-devel
git
zsh
brave
python
python-pip
nodejs
npm
java-openjdk
gcc
docker
docker-compose
jupyter-notebook
postgresql
)

aur_packages=(
    brave-bin
    spotify
    visual-studio-code-bin
)

echo "=== Updating system ==="
sudo pacman -Syu --noconfirm

install_yay

echo "=== Installing official packages ==="
for pkg in "${official_packages[@]}"; do
    echo "Installing $pkg..."
    sudo pacman -S --noconfirm --needed "$pkg"
done

echo "=== Installing AUR packages ==="
for pkg in "${aur_packages[@]}"; do
    echo "Installing $pkg..."
    yay -S --noconfirm --needed "$pkg"
done

echo "=== All done! ✅ ==="
