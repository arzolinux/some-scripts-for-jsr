#!/bin/bash

#conf (please edit this for your liking)
WALLPAPER_BASE_DIR="$HOME/SH/Theme_Manager/wallpapers"
CURRENT_THEME_FILE="/tmp/current_theme"
ROFI_CONFIG="$HOME/SH/Theme_Manager/theme_select.rasi"

# Get current theme
if [[ -f "$CURRENT_THEME_FILE" ]]; then
    current_theme=$(cat "$CURRENT_THEME_FILE")
else
  
    current_theme="General"
fi

#find the dir
wall_dir="$WALLPAPER_BASE_DIR/$current_theme"
if [[ ! -d "$wall_dir" ]]; then
     
     found_dir=$(find "$WALLPAPER_BASE_DIR" -maxdepth 1 -type d -iname "*$current_theme*" | head -n 1)
     if [[ -n "$found_dir" ]]; then
         wall_dir="$found_dir"
     else
         wall_dir="$WALLPAPER_BASE_DIR/General"
     fi
fi


set_wallpaper() {
    local img="$1"
    if command -v swww >/dev/null 2>&1; then
        swww img "$img" --transition-type outer --transition-pos 0.5,0.5 --transition-step 90 --transition-duration 1.5 --transition-fps 60
    elif command -v hyprctl >/dev/null 2>&1; then
         hyprctl hyprpaper unload all
         hyprctl hyprpaper preload "$img"
         hyprctl hyprpaper wallpaper ",$img"
    elif command -v feh >/dev/null 2>&1; then
        feh --bg-fill "$img"
    fi
    notify-send "Wallpaper" "Changed to $(basename "$img")"
}


wallpapers=$(find "$wall_dir" -type f -printf "%f\n" | sort)

if [[ -z "$wallpapers" ]]; then
    notify-send "Error" "No wallpapers found in $wall_dir"
    exit 1
fi


selected_wallpaper_name=$(echo "$wallpapers" | rofi -dmenu -i -theme "$ROFI_CONFIG" -p "Wallpaper")


if [[ -n "$selected_wallpaper_name" ]]; then
    full_path="$wall_dir/$selected_wallpaper_name"
    if [[ -f "$full_path" ]]; then
        
        if command -v matugen >/dev/null 2>&1; then
             matugen image "$full_path"
             sleep 0.5
        fi

        set_wallpaper "$full_path"
       
        pkill -SIGUSR2 waybar
 
        pkill -SIGUSR1 kitty
    else
        notify-send "Error" "Selected wallpaper file not found: $selected_wallpaper_name"
    fi
fi
