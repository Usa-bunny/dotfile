#!/usr/bin/env bash
WALL_DIR="$HOME/Pictures/Wallpapers"
[ ! -d "$WALL_DIR" ] && WALL_DIR="$HOME/Pictures"

IMG=$(find "$WALL_DIR" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | shuf -n 1)

if [ -n "$IMG" ]; then
    ln -sf "$IMG" /tmp/lock_wall.jpg
fi

pidof hyprlock || hyprlock