#!/bin/bash

# ── Authentication ────────────────────────────────────────
eval $(/usr/bin/gnome-keyring-daemon --start --components=pkcs11,secrets,ssh,gpg)
export SSH_AUTH_SOCK

# ── Polkit agent (needed for privilege escalation dialogs) ─
/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &

# ── XDG Desktop Portal ───────────────────────────────────
sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP &

# ── Wallpaper ─────────────────────────────────────────────
swww-daemon &
sleep 0.5
swww img ~/wallpapers/wallpaper.png --transition-type any --transition-duration 2

# ── Notification daemon ───────────────────────────────────
dunst &

# ── Idle management ───────────────────────────────────────
hypridle &

# ── Clipboard history ─────────────────────────────────────
wl-paste --watch cliphist store &

# ── System tray applets ───────────────────────────────────
nm-applet --indicator &
blueman-applet &
