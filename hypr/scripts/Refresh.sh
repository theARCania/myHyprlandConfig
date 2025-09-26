#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# FINAL UNIFIED REFRESH SCRIPT

# --- Part 1: Run Wallust on the correct original wallpaper ---
ORIGINAL_WALLPAPER_FILE="$HOME/.config/hypr/.current_wallpaper_original"
if [ -f "$ORIGINAL_WALLPAPER_FILE" ]; then
    WALLPAPER_PATH=$(cat "$ORIGINAL_WALLPAPER_FILE")
    if [ -n "$WALLPAPER_PATH" ]; then
        wallust run "$WALLPAPER_PATH" -s # Run wallust to generate new themes
    fi
fi

# --- Part 2: Kill and restart themed applications ---
_ps=(waybar rofi swaync ags)
for _prs in "${_ps[@]}"; do
    if pidof "${_prs}" >/dev/null; then
        pkill "${_prs}"
    fi
done
killall -SIGUSR2 waybar
ags -q && ags &

sleep 0.2 # A small sleep can prevent issues
waybar &

swaync > /dev/null 2>&1 &
swaync-client --reload-config


# --- Part 3: Apply Hyprland Border Colors ---
HYPR_COLORS="$HOME/.config/hypr/wallust/wallust-hyprland.conf"
if [ -f "$HYPR_COLORS" ]; then
    source "$HYPR_COLORS"
    active_border_col2=$(echo "$color2" | sed 's/rgb(\(.*\))/\1/')
    active_border_col4=$(echo "$color4" | sed 's/rgb(\(.*\))/\1/')
    inactive_border_col=$(echo "$color1" | sed 's/rgb(\(.*\))/\1/')
    hyprctl keyword general:col.active_border "rgb($active_border_col2) rgb($active_border_col4) 45deg"
    hyprctl keyword general:col.inactive_border "rgb($inactive_border_col)"
fi

# --- Part 4: Reload Colors in Open Kitty Terminals ---
# Using kitty's remote control feature to instantly apply the new theme
if command -v kitty &> /dev/null; then
    kitty @ set-colors --all --configured ~/.config/kitty/kitty.conf
fi

exit 0
