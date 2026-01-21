#!/bin/bash

#PLEASE look over this
THEME_DIR="$HOME/SH/Theme_Manager/themes"
WALLPAPER_BASE_DIR="$HOME/SH/Theme_Manager/wallpapers"
ROFI_CONFIG="$HOME/SH/Theme_Manager/theme_select.rasi"
CURRENT_THEME_FILE="/tmp/current_theme"


if [[ ! -d "$THEME_DIR" ]]; then
    notify-send "Error" "Theme directory not found: $THEME_DIR"
    exit 1
fi

#generate list of themes
# files should be like 'Gruvbox.png' -> 'Gruvbox'
themes=$(ls "$THEME_DIR" | sed 's/\.[^.]*$//')

if [[ -z "$themes" ]]; then
    notify-send "Error" "No themes found in $THEME_DIR"
    exit 1
fi

#show the menu 
selected_theme=$(echo "$themes" | rofi -dmenu -i -p "Select Theme" -theme "$ROFI_CONFIG")


if [[ -n "$selected_theme" ]]; then
   
    image_file=$(find "$THEME_DIR" -name "$selected_theme.*" | head -n 1)
    
    if [[ -f "$image_file" ]]; then
        # runs matugen
        matugen image "$image_file"
        sleep 0.5
        
       
        wall_dir="$WALLPAPER_BASE_DIR/$selected_theme"
        
        
        if [[ ! -d "$wall_dir" ]]; then
             found_dir=$(find "$WALLPAPER_BASE_DIR" -maxdepth 1 -type d -iname "*$selected_theme*" | head -n 1)
             if [[ -n "$found_dir" ]]; then
                 wall_dir="$found_dir"
             fi
        fi

        if [[ -d "$wall_dir" ]]; then
            
            wallpaper=$(find "$wall_dir" -type f | shuf -n 1)
            
            if [[ -n "$wallpaper" ]]; then
                # uses swww and feh if else
                if command -v swww >/dev/null 2>&1; then
                    swww img "$wallpaper" --transition-type outer --transition-pos 0.5,0.5 --transition-step 90 --transition-duration 1.5 --transition-fps 60
                elif command -v hyprctl >/dev/null 2>&1; then
                   
                     hyprctl hyprpaper unload all
                     hyprctl hyprpaper preload "$wallpaper"
                     hyprctl hyprpaper wallpaper ",$wallpaper"
                elif command -v feh >/dev/null 2>&1; then
                    feh --bg-fill "$wallpaper"
                fi
                
               
                echo "$selected_theme" > "$CURRENT_THEME_FILE"
                
                notify-send "Theme Changed" "Switched to $selected_theme"
            else
                 notify-send "Warning" "No wallpapers found in $wall_dir"
            fi
        else
            
            notify-send "Theme Changed" "Matugen updated, but no specific wallpaper folder found for $selected_theme"
        fi
        
        
        pkill -SIGUSR2 waybar
        
        #reload kitty/waybar ^
        pkill -SIGUSR1 kitty
        
    else
        notify-send "Error" "Source image for theme $selected_theme not found."
    fi
fi
