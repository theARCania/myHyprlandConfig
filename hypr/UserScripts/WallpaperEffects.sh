#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
# Wallpaper Effects using ImageMagick (SUPER SHIFT W) - FINAL VERSION

# Variables
terminal=kitty
wallpaper_current="$HOME/.config/hypr/wallpaper_effects/.wallpaper_current"
wallpaper_output="$HOME/.config/hypr/wallpaper_effects/.wallpaper_modified"
SCRIPTSDIR="$HOME/.config/hypr/scripts"
focused_monitor=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
rofi_theme="$HOME/.config/rofi/config-wallpaper-effect.rasi"
iDIR="$HOME/.config/swaync/images"

# swww transition config
FPS=30
TYPE="wipe"
DURATION=1
BEZIER=".43,1.19,1,.4"
SWWW_PARAMS="--transition-fps $FPS --transition-type $TYPE --transition-duration $DURATION --transition-bezier $BEZIER"

# --- CORRECTED FUNCTION TO GET THE ORIGINAL WALLPAPER ---
update_current_wallpaper() {
    local original_wallpaper_file="$HOME/.config/hypr/.current_wallpaper_original"

    if [ -f "$original_wallpaper_file" ]; then
        # Read the path of the clean, original wallpaper
        local original_wallpaper_path=$(cat "$original_wallpaper_file")

        # Copy the original wallpaper to our working directory
        if [ -n "$original_wallpaper_path" ]; then
            cp "$original_wallpaper_path" "$wallpaper_current"
        fi
    fi
}

# Define ImageMagick effects (shortened for brevity, your effects are unchanged)
declare -A effects=(
    ["No Effects"]="no-effects"
    ["Black & White"]="convert $wallpaper_current -colorspace gray -sigmoidal-contrast 10,40% $wallpaper_output"
    ["Blurred"]="convert $wallpaper_current -blur 0x10 $wallpaper_output"
    ["Charcoal"]="convert $wallpaper_current -charcoal 0x5 $wallpaper_output"
    ["Edge Detect"]="convert $wallpaper_current -edge 1 $wallpaper_output"
    ["Emboss"]="convert $wallpaper_current -emboss 0x5 $wallpaper_output"
    ["Frame Raised"]="convert $wallpaper_current +raise 150 $wallpaper_output"
    ["Frame Sunk"]="convert $wallpaper_current -raise 150 $wallpaper_output"
    ["Negate"]="convert $wallpaper_current -negate $wallpaper_output"
    ["Oil Paint"]="convert $wallpaper_current -paint 4 $wallpaper_output"
    ["Posterize"]="convert $wallpaper_current -posterize 4 $wallpaper_output"
    ["Polaroid"]="convert $wallpaper_current -polaroid 0 $wallpaper_output"
    ["Sepia Tone"]="convert $wallpaper_current -sepia-tone 65% $wallpaper_output"
    ["Solarize"]="convert $wallpaper_current -solarize 80% $wallpaper_output"
    ["Sharpen"]="convert $wallpaper_current -sharpen 0x5 $wallpaper_output"
    ["Vignette"]="convert $wallpaper_current -vignette 0x3 $wallpaper_output"
    ["Vignette-black"]="convert $wallpaper_current -background black -vignette 0x3 $wallpaper_output"
    ["Zoomed"]="convert $wallpaper_current -gravity Center -extent 1:1 $wallpaper_output"
)

# Function to apply no effects
no-effects() {
    swww img -o "$focused_monitor" "$wallpaper_current" $SWWW_PARAMS &&
    wait $!
    wallust run "$wallpaper_current" -s &&
    wait $!
    sleep 2
    "$SCRIPTSDIR/Refresh.sh"
    notify-send -u low -i "$iDIR/ja.png" "No wallpaper" "effects applied"
    cp "$wallpaper_current" "$wallpaper_output"
}

# Main function
main() {
    update_current_wallpaper

    options=("No Effects")
    for effect in "${!effects[@]}"; do
        [[ "$effect" != "No Effects" ]] && options+=("$effect")
    done
    choice=$(printf "%s\n" "${options[@]}" | LC_COLLATE=C sort | rofi -dmenu -i -config $rofi_theme)

    if [[ -n "$choice" ]]; then
        if [[ "$choice" == "No Effects" ]]; then
            no-effects
        elif [[ "${effects[$choice]+exists}" ]]; then
            notify-send -u normal -i "$iDIR/ja.png"  "Applying:" "$choice effects"
            eval "${effects[$choice]}"
            sleep 1
            swww img -o "$focused_monitor" "$wallpaper_output" $SWWW_PARAMS &
            sleep 2
            wallust run "$wallpaper_output" -s &
            sleep 1
            "${SCRIPTSDIR}/Refresh.sh"
            notify-send -u low -i "$iDIR/ja.png" "$choice" "effects applied"
        fi
    fi
}

if pidof rofi > /dev/null; then pkill rofi; fi
main
