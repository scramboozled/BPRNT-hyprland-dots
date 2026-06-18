#!/bin/bash

set -e

echo "🔧 Increasing font sizes globally..."

# --- GTK 3.0 ---
GTK3_CONFIG="$HOME/.config/gtk-3.0/settings.ini"
mkdir -p "$(dirname "$GTK3_CONFIG")"
sed -i '/^gtk-font-name/d' "$GTK3_CONFIG" 2>/dev/null || true
echo -e "[Settings]\ngtk-font-name = Noto Sans 14" > "$GTK3_CONFIG"

# --- GTK 4.0 ---
GTK4_CONFIG="$HOME/.config/gtk-4.0/settings.ini"
mkdir -p "$(dirname "$GTK4_CONFIG")"
sed -i '/^gtk-font-name/d' "$GTK4_CONFIG" 2>/dev/null || true
echo -e "[Settings]\ngtk-font-name = Noto Sans 14" > "$GTK4_CONFIG"

# --- Qt5 (qt5ct) ---
QT5CT_CONFIG="$HOME/.config/qt5ct/qt5ct.conf"
mkdir -p "$(dirname "$QT5CT_CONFIG")"
cat > "$QT5CT_CONFIG" <<EOF
[Fonts]
fixed="JetBrains Mono,12,-1,5,50,0,0,0,0,0"
general="Noto Sans,14,-1,5,50,0,0,0,0,0"
EOF

# --- Alacritty ---
ALACRITTY_CONFIG="$HOME/.config/alacritty/alacritty.yml"
if [ -f "$ALACRITTY_CONFIG" ]; then
  sed -i '/^[ ]*size:/s/[0-9.]\+/14/' "$ALACRITTY_CONFIG"
fi

# --- Kitty ---
KITTY_CONFIG="$HOME/.config/kitty/kitty.conf"
if [ -f "$KITTY_CONFIG" ]; then
  sed -i '/^font_size/s/[0-9.]\+/14/' "$KITTY_CONFIG"
fi

# --- Foot ---
FOOT_CONFIG="$HOME/.config/foot/foot.ini"
if [ -f "$FOOT_CONFIG" ]; then
  sed -i '/^font=/s/size=[0-9]\+/size=14/' "$FOOT_CONFIG"
fi

# --- Xft DPI (optional for XWayland apps) ---
echo "Xft.dpi: 120" > ~/.Xresources
xrdb -merge ~/.Xresources

echo "✅ Font sizes updated. You may need to restart some applications or relogin."

