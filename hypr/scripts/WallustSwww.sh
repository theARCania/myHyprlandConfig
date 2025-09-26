#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Wallust Colors for current wallpaper (Corrected Version)

# Define the path to the swww cache directory
cache_dir="$HOME/.cache/swww/"

# Get current focused monitor
current_monitor=$(hyprctl monitors | awk '/^Monitor/{name=$2} /focused: yes/{print name}')

# Construct the full path to the cache file
cache_file="$cache_dir$current_monitor"

# Check if the cache file exists for the current monitor output
if [ -f "$cache_file" ]; then
    # Get the wallpaper path from the cache file using a corrected command
    wallpaper_path=$(sed 's|^[^/]*\/||;s|%$||' "$cache_file")

    # If the path is valid, proceed
    if [ -n "$wallpaper_path" ]; then
        if ln -sf "$wallpaper_path" "$HOME/.config/rofi/.current_wallpaper"; then
            cp -r "$wallpaper_path" "$HOME/.config/hypr/wallpaper_effects/.wallpaper_current"
            wallust run "$wallpaper_path" -s
        fi
    fi
fi
